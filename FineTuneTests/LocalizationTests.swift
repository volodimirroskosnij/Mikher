// FineTuneTests/LocalizationTests.swift
import Testing
import Foundation
import AudioToolbox
@testable import FineTune

@Suite("AppLanguage & Localization")
struct LocalizationTests {

    // MARK: - AppLanguage Codable & Defaults

    @Test("AppLanguage allCases round-trip cleanly through JSON")
    func languageCodableRoundTrip() throws {
        #expect(AppLanguage.allCases.count == 3)
        for lang in AppLanguage.allCases {
            let data = try JSONEncoder().encode(lang)
            let decoded = try JSONDecoder().decode(AppLanguage.self, from: data)
            #expect(decoded == lang)
        }
    }

    @Test("AppSettings.language defaults to .system when key is absent")
    func missingLanguageKeyDefaultsToSystem() throws {
        let json = """
        {
          "launchAtLogin": false,
          "menuBarIconStyle": "Default"
        }
        """
        let decoded = try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))
        #expect(decoded.language == .system)
    }

    @Test("AppSettings.language persists explicit English and Ukrainian")
    func explicitLanguageRoundTrip() throws {
        for expected in [AppLanguage.english, .ukrainian] {
            var settings = AppSettings()
            settings.language = expected
            let data = try JSONEncoder().encode(settings)
            let decoded = try JSONDecoder().decode(AppSettings.self, from: data)
            #expect(decoded.language == expected)
        }
    }

    @Test("resolveSystemLanguage selects Ukrainian when uk leads preferred languages")
    func systemLanguageResolution() {
        #expect(AppLanguage.resolveSystemLanguage(preferredLanguages: ["uk-UA", "en-US"]) == .ukrainian)
        #expect(AppLanguage.resolveSystemLanguage(preferredLanguages: ["uk", "en"]) == .ukrainian)
        #expect(AppLanguage.resolveSystemLanguage(preferredLanguages: ["en-US", "uk-UA"]) == .english)
        #expect(AppLanguage.resolveSystemLanguage(preferredLanguages: ["fr-FR"]) == .english)
        #expect(AppLanguage.resolveSystemLanguage(preferredLanguages: []) == .english)
    }

    @Test("Language autonyms remain recognizable regardless of active UI language")
    func autonymsStayReadable() {
        for uiLang in [ResolvedLanguage.english, .ukrainian] {
            #expect(AppLanguage.english.displayName(in: uiLang) == "English")
            #expect(AppLanguage.ukrainian.displayName(in: uiLang) == "Українська")
        }
        #expect(AppLanguage.system.displayName(in: .english) == "System")
        #expect(AppLanguage.system.displayName(in: .ukrainian) == "Системна")
    }

    // MARK: - SettingsManager Live Switching

    @Test("SettingsManager updates and persists language switch immediately")
    @MainActor
    func settingsManagerLanguageSwitch() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("MikherLocalizationTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }

        let manager = SettingsManager(directory: dir)
        #expect(manager.appSettings.language == .system)

        manager.appSettings.language = .ukrainian
        #expect(manager.appSettings.language == .ukrainian)
        manager.flushSync()

        let reloaded = SettingsManager(directory: dir)
        #expect(reloaded.appSettings.language == .ukrainian)
    }

    // MARK: - Ukrainian Pluralization

    @Test("Ukrainian pluralization follows 1 / 2-4 / 5+ and 11-14 rules")
    func ukrainianPluralRules() {
        #expect(L10n.ukPlural(0, one: "програма", few: "програми", many: "програм") == "програм")
        #expect(L10n.ukPlural(1, one: "програма", few: "програми", many: "програм") == "програма")
        #expect(L10n.ukPlural(2, one: "програма", few: "програми", many: "програм") == "програми")
        #expect(L10n.ukPlural(4, one: "програма", few: "програми", many: "програм") == "програми")
        #expect(L10n.ukPlural(5, one: "програма", few: "програми", many: "програм") == "програм")
        #expect(L10n.ukPlural(11, one: "програма", few: "програми", many: "програм") == "програм")
        #expect(L10n.ukPlural(12, one: "програма", few: "програми", many: "програм") == "програм")
        #expect(L10n.ukPlural(21, one: "програма", few: "програми", many: "програм") == "програма")
        #expect(L10n.ukPlural(23, one: "програма", few: "програми", many: "програм") == "програми")
    }

    // MARK: - Coverage of Enum & Helper Translations

    @Test("All enum display strings provide non-empty English and Ukrainian translations")
    func allEnumsHaveLocalizedStrings() {
        for lang in [ResolvedLanguage.english, .ukrainian] {
            for pref in AppearancePreference.allCases {
                #expect(!pref.displayName(in: lang).isEmpty)
            }
            for size in MenuBarPopupSize.allCases {
                #expect(!size.displayName(in: lang).isEmpty)
            }
            for style in MenuBarIconStyle.allCases {
                #expect(!style.displayName(in: lang).isEmpty)
            }
            for step in VolumeHotkeyStep.allCases {
                #expect(!step.displayName(in: lang).isEmpty)
            }
            for action in ShortcutAction.allCases {
                #expect(!action.displayName(in: lang).isEmpty)
                #expect(!L10n.Settings.shortcutDescription(action, in: lang).isEmpty)
            }
            for category in EQPreset.Category.allCases {
                #expect(!category.displayName(in: lang).isEmpty)
            }
            for preset in EQPreset.allCases {
                #expect(!preset.displayName(in: lang).isEmpty)
            }
            for category in DeviceIconCatalog.categories {
                #expect(!category.displayName(in: lang).isEmpty)
            }
        }
    }

    @Test("Ukrainian translations differ meaningfully from English across key UI labels")
    func ukrainianStringsLocalized() {
        #expect(L10n.Settings.windowTitle(.ukrainian) == "Налаштування Mikher")
        #expect(L10n.Settings.tabGeneral(.ukrainian) == "Загальні")
        #expect(L10n.Popup.quit(.ukrainian) == "Вихід")
        #expect(L10n.Popup.appsHeader(.ukrainian) == "Програми")
        #expect(L10n.Device.systemAudio(.ukrainian) == "Системний звук")
        #expect(L10n.Device.devicesCount(2, in: .ukrainian) == "2 пристрої")
        #expect(L10n.Device.devicesCount(5, in: .ukrainian) == "5 пристроїв")
        #expect(L10n.Notifications.reconnectedBody(device: "AirPods", count: 1, in: .ukrainian)
            .contains("1 програма повернулася"))
        #expect(L10n.Notifications.reconnectedBody(device: "AirPods", count: 5, in: .ukrainian)
            .contains("5 програм повернулися"))
    }

    @Test("DeviceIconCatalog search supports Ukrainian queries")
    func ukrainianIconSearch() {
        let headphoneHits = DeviceIconCatalog.matching("навушники").map(\.symbol)
        #expect(headphoneHits.contains("headphones"))

        let micHits = DeviceIconCatalog.matching("мікрофон").map(\.symbol)
        #expect(micHits.contains("mic"))
    }

    @Test("DeviceInspectorInfo and DeviceDetailSheet formatters support Ukrainian while preserving English defaults")
    @MainActor
    func inspectorLocalizedFormatting() {
        #expect(DeviceInspectorInfo.formatSampleRate(48_000) == "48 kHz")
        #expect(DeviceInspectorInfo.formatSampleRate(48_000, in: .ukrainian) == "48 кГц")

        var asbd = AudioStreamBasicDescription()
        asbd.mFormatID = kAudioFormatLinearPCM
        asbd.mBitsPerChannel = 24
        #expect(DeviceInspectorInfo.formatPhysicalFormat(asbd) == "24-bit PCM")
        #expect(DeviceInspectorInfo.formatPhysicalFormat(asbd, in: .ukrainian) == "24-біт PCM")

        #expect(DeviceDetailSheet.tierDisplayName(.hardware) == "Hardware")
        #expect(DeviceDetailSheet.tierDisplayName(.hardware, in: .ukrainian) == "Апаратний")
        #expect(DeviceDetailSheet.tierDisplayName(.software, in: .ukrainian) == "Програмний")
    }
}
