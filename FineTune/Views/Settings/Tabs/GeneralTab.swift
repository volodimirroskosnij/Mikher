// FineTune/Views/Settings/Tabs/GeneralTab.swift
import SwiftUI

@MainActor
struct GeneralTab: View {
    @Bindable var settings: SettingsManager
    let onResetAll: () -> Void

    @State private var showResetConfirmation = false
    @Environment(\.appLanguage) private var lang

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                generalSection
                menuBarSection
                dataSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.never)
        .confirmationDialog(
            L10n.Settings.resetConfirmTitle(lang),
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button(L10n.Settings.resetButton(lang), role: .destructive) { onResetAll() }
            Button(L10n.Settings.cancelButton(lang), role: .cancel) {}
        } message: {
            Text(L10n.Settings.resetConfirmMessage(lang))
        }
    }

    // MARK: - General

    private var generalSection: some View {
        SettingsSection(L10n.Settings.sectionGeneral(lang)) {
            SettingsRow(
                L10n.Settings.launchAtLogin(lang),
                description: L10n.Settings.launchAtLoginDesc(lang)
            ) {
                Toggle("", isOn: $settings.appSettings.launchAtLogin)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
            }
            SettingsRowDivider()
            SettingsRow(
                L10n.Language.title(lang),
                description: L10n.Language.description(lang)
            ) {
                Picker("", selection: $settings.appSettings.language) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(option.displayName(in: lang)).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            SettingsRowDivider()
            SettingsRow(
                L10n.Settings.theme(lang),
                description: L10n.Settings.themeDesc(lang)
            ) {
                ThemeTilePicker(selection: $settings.appSettings.appearance)
            }
            SettingsRowDivider()
            SettingsRow(
                L10n.Settings.deviceDisconnectAlerts(lang),
                description: L10n.Settings.deviceDisconnectAlertsDesc(lang)
            ) {
                Toggle("", isOn: $settings.appSettings.showDeviceDisconnectAlerts)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
            }
        }
    }

    // MARK: - Menu Bar

    private var menuBarSection: some View {
        SettingsSection(L10n.Settings.sectionMenuBar(lang)) {
            SettingsRow(
                L10n.Settings.iconStyle(lang),
                description: L10n.Settings.iconStyleDesc(lang)
            ) {
                IconStyleSegmentedControl(selection: $settings.appSettings.menuBarIconStyle)
            }
            SettingsRowDivider()
            SettingsRow(
                L10n.Settings.popupSize(lang),
                description: L10n.Settings.popupSizeDesc(lang)
            ) {
                PopupSizeTilePicker(selection: $settings.appSettings.popupSize)
            }
        }
    }

    // MARK: - Data

    private var dataSection: some View {
        SettingsSection(L10n.Settings.sectionData(lang)) {
            SettingsRow(
                L10n.Settings.resetAllSettings(lang),
                description: L10n.Settings.resetAllSettingsDesc(lang)
            ) {
                Button(role: .destructive) {
                    showResetConfirmation = true
                } label: {
                    Text(L10n.Settings.resetButton(lang))
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .controlSize(.small)
            }
        }
    }
}
