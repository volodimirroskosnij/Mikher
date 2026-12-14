// FineTune/Views/Settings/SettingsRootView.swift
import SwiftUI

@MainActor
struct SettingsRootView: View {
    @Bindable var settings: SettingsManager
    @Bindable var audioEngine: AudioEngine
    @Bindable var deviceVolumeMonitor: DeviceVolumeMonitor
    @Bindable var accessibility: AccessibilityPermissionService
    @Bindable var mediaKeyStatus: MediaKeyStatus
    let mediaKeyMonitor: MediaKeyMonitor
    let shortcutsRegistry: ShortcutsRegistry
    @ObservedObject var updateManager: UpdateManager

    enum Section: String, Hashable, CaseIterable, Identifiable {
        case general, audio, shortcuts, updates, about
        var id: Self { self }
    }

    @State private var selection: Section = .general

    private var resolvedLanguage: ResolvedLanguage {
        settings.appSettings.language.resolved
    }

    var body: some View {
        let lang = resolvedLanguage
        TabView(selection: $selection) {
            GeneralTab(
                settings: settings,
                onResetAll: {
                    audioEngine.handleSettingsReset()
                    deviceVolumeMonitor.setSystemFollowDefault()
                }
            )
            .tabItem { Label(L10n.Settings.tabGeneral(lang), systemImage: "gearshape") }
            .tag(Section.general)

            AudioTab(
                settings: settings,
                audioEngine: audioEngine,
                deviceVolumeMonitor: deviceVolumeMonitor
            )
            .tabItem { Label(L10n.Settings.tabAudio(lang), systemImage: "speaker.wave.2") }
            .tag(Section.audio)

            ShortcutsTab(
                settings: settings,
                accessibility: accessibility,
                mediaKeyStatus: mediaKeyStatus,
                mediaKeyMonitor: mediaKeyMonitor,
                shortcutsRegistry: shortcutsRegistry
            )
            .tabItem { Label(L10n.Settings.tabShortcuts(lang), systemImage: "command") }
            .tag(Section.shortcuts)

            UpdatesTab(updateManager: updateManager)
                .tabItem { Label(L10n.Settings.tabUpdates(lang), systemImage: "arrow.triangle.2.circlepath") }
                .tag(Section.updates)

            AboutTab()
                .tabItem { Label(L10n.Settings.tabAbout(lang), systemImage: "info.circle") }
                .tag(Section.about)
        }
        .frame(width: 720, height: 560)
        .environment(\.appLanguage, lang)
        .environment(\.locale, lang.locale)
        .preferredColorScheme(settings.appSettings.appearance.swiftUIColorScheme)
        .background(WindowAppearanceBridge(appearance: settings.appSettings.appearance.nsAppearance))
        .background(WindowTitleBridge(title: L10n.Settings.windowTitle(lang)))
    }
}
