// FineTuneTests/AutoEQCatalogAndManagerTests.swift
import Testing
import Foundation
@testable import FineTune

@Suite("AutoEQ — catalog parsing, offline cache fallback, and search index")
@MainActor
struct AutoEQCatalogAndManagerTests {
    private let sampleIndexMarkdown = """
    - [64 Audio A12t (m15 Apex module)](./oratory1990/64%20Audio%20A12t%20(m15%20Apex%20module)) by oratory1990
    - [Sennheiser HD 600](./Rtings/Sennheiser%20HD%20600) by Rtings on KEMAR
    - [Sennheiser HD 600](./oratory1990/Sennheiser%20HD%20600) by oratory1990 on GRAS 45BC-10
    - [Malformed Line Without Link
    """

    @Test("parseIndexMarkdown handles parentheses, URL decoding, and source priority")
    func parseIndexDeduplicatesByPriority() {
        let entries = AutoEQFetcher.parseIndexMarkdown(sampleIndexMarkdown)
        #expect(entries.count == 2)

        let a12t = entries.first { $0.name.contains("A12t") }
        #expect(a12t?.relativePath == "oratory1990/64 Audio A12t (m15 Apex module)")
        #expect(a12t?.measuredBy == "oratory1990")

        let hd600 = entries.first { $0.name == "Sennheiser HD 600" }
        #expect(hd600?.measuredBy == "oratory1990")
    }

    @Test("Failed background refresh with cached catalog keeps catalogState loaded instead of stuck loading")
    func offlineBackgroundRefreshKeepsLoadedState() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("AutoEQFetcherTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tempDir) }

        // Seed stale cache by saving via a fetcher that succeeds, then backdating the file.
        let indexData = Data(sampleIndexMarkdown.utf8)
        let okResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!, statusCode: 200, httpVersion: nil, headerFields: nil
        )!
        let seedingFetcher = AutoEQFetcher(directory: tempDir) { _ in (indexData, okResponse) }
        await seedingFetcher.refreshCatalogFromGitHub()
        #expect(seedingFetcher.catalogState == .loaded)

        let cacheFile = tempDir.appendingPathComponent("autoeq-catalog.json")
        let oldDate = Date(timeIntervalSinceNow: -10 * 24 * 3600)
        try FileManager.default.setAttributes([.modificationDate: oldDate], ofItemAtPath: cacheFile.path)

        // New fetcher hits a network failure during stale background refresh.
        let failingFetcher = AutoEQFetcher(directory: tempDir) { _ in
            throw URLError(.notConnectedToInternet)
        }
        await failingFetcher.loadCatalog()
        await failingFetcher.refreshCatalogFromGitHub()

        #expect(failingFetcher.catalogState == .loaded)
        #expect(failingFetcher.catalog.count == 2)
    }

    @Test("AutoEQProfileManager rebuilds search index when onCatalogUpdated fires and preserves preamp setting")
    func managerRebuildsIndexAndPreampTracksFlag() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("AutoEQManagerTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let indexData = Data(sampleIndexMarkdown.utf8)
        let okResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!, statusCode: 200, httpVersion: nil, headerFields: nil
        )!
        let fetcher = AutoEQFetcher(directory: tempDir) { _ in (indexData, okResponse) }
        let loader = AutoEQProfileLoader(directory: tempDir.appendingPathComponent("AutoEQ"))
        let manager = AutoEQProfileManager(loader: loader, fetcher: fetcher)

        // Poll up to 1s for manager's init Task to populate catalog + search index.
        for _ in 0..<20 {
            if !manager.search(query: "HD 600").entries.isEmpty { break }
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(manager.search(query: "HD 600").entries.count == 1)

        // Verify AutoEQProcessor exposes isPreampEnabled for secondary tap propagation.
        let processor = AutoEQProcessor(sampleRate: 48_000)
        #expect(processor.isPreampEnabled == true)
        processor.setPreampEnabled(false)
        #expect(processor.isPreampEnabled == false)
    }
}
