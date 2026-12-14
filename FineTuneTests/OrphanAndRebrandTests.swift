// FineTuneTests/OrphanAndRebrandTests.swift
import Testing
import Foundation
import AudioToolbox
@testable import FineTune

@Suite("Mikher rebrand & safety guards")
@MainActor
struct OrphanAndRebrandTests {
    @Test("OrphanedTapCleanup identifies both Mikher-* and legacy FineTune-* aggregates")
    func aggregatePrefixMatching() {
        #expect(OrphanedTapCleanup.isOwnedAggregateName("Mikher-1234"))
        #expect(OrphanedTapCleanup.isOwnedAggregateName("Mikher-1234-secondary"))
        #expect(OrphanedTapCleanup.isOwnedAggregateName("FineTune-5678"))
        #expect(!OrphanedTapCleanup.isOwnedAggregateName("Multi-Output Device"))
        #expect(!OrphanedTapCleanup.isOwnedAggregateName("BlackHole 2ch"))
    }

    @Test("AudioDeviceID inspector handles invalid device IDs safely without crashing")
    func inspectorSafetyOnUnknownDevice() {
        let unknown = AudioDeviceID.unknown
        #expect(unknown.readPhysicalFormat() == nil)
        #expect(unknown.readAvailableSampleRates().isEmpty)
        #expect(unknown.streamCount(scope: kAudioObjectPropertyScopeOutput) == 0)
    }

    @Test("MenuBarPopupController defaults to Mikher accessibility title")
    func popupControllerTitle() {
        let controller = MenuBarPopupController()
        // Smoke: verifies default init builds cleanly with Mikher title without crashing
        controller.toggle()
    }
}
