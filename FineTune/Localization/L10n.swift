// FineTune/Localization/L10n.swift
import Foundation
import SwiftUI

// MARK: - SwiftUI Environment Key

private struct AppLanguageKey: EnvironmentKey {
    static let defaultValue: ResolvedLanguage = AppLanguage.system.resolved
}

extension EnvironmentValues {
    var appLanguage: ResolvedLanguage {
        get { self[AppLanguageKey.self] }
        set { self[AppLanguageKey.self] = newValue }
    }
}

// MARK: - Localized String Tables (English & Ukrainian)

/// Type-safe, live-switchable localization for Mikher (`en` and `uk`).
/// Uses explicit `ResolvedLanguage` lookup so changing the language in Settings
/// updates every SwiftUI view, popover, HUD, window title, and notification
/// immediately without requiring an app restart.
nonisolated enum L10n {

    // MARK: - Ukrainian Pluralization

    /// Standard Slavic 3-form plural helper: 1 ("програма"), 2–4 ("програми"), 5+ ("програм").
    static func ukPlural(_ count: Int, one: String, few: String, many: String) -> String {
        let absCount = abs(count)
        let mod100 = absCount % 100
        if (11...14).contains(mod100) {
            return many
        }
        switch absCount % 10 {
        case 1: return one
        case 2, 3, 4: return few
        default: return many
        }
    }

    // MARK: - Language Picker

    enum Language {
        static func system(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "System"
            case .ukrainian: "Системна"
            }
        }

        static func title(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Language"
            case .ukrainian: "Мова"
            }
        }

        static func description(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Match macOS, or choose English or Українська"
            case .ukrainian: "Як у macOS або виберіть English чи Українську"
            }
        }
    }

    // MARK: - Settings

    enum Settings {
        static func windowTitle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Mikher Settings"
            case .ukrainian: "Налаштування Mikher"
            }
        }

        static func tabGeneral(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "General"
            case .ukrainian: "Загальні"
            }
        }

        static func tabAudio(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Audio"
            case .ukrainian: "Звук"
            }
        }

        static func tabShortcuts(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Shortcuts"
            case .ukrainian: "Клавіші"
            }
        }

        static func tabUpdates(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Updates"
            case .ukrainian: "Оновлення"
            }
        }

        static func tabAbout(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "About"
            case .ukrainian: "Про програму"
            }
        }

        // General Tab
        static func sectionGeneral(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "General"
            case .ukrainian: "Загальні"
            }
        }

        static func launchAtLogin(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Launch at Login"
            case .ukrainian: "Запускати під час входу"
            }
        }

        static func launchAtLoginDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Start Mikher when you log in"
            case .ukrainian: "Запускати Mikher автоматично після входу в систему"
            }
        }

        static func theme(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Theme"
            case .ukrainian: "Тема"
            }
        }

        static func themeDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Match macOS, or lock to Light or Dark"
            case .ukrainian: "Як у macOS або зафіксувати світлу чи темну"
            }
        }

        static func deviceDisconnectAlerts(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Device Disconnect Alerts"
            case .ukrainian: "Сповіщення про пристрої"
            }
        }

        static func deviceDisconnectAlertsDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Show notification when an audio device disconnects"
            case .ukrainian: "Показувати сповіщення при підключенні або відключенні аудіопристрою"
            }
        }

        static func sectionMenuBar(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Menu Bar"
            case .ukrainian: "Рядок меню"
            }
        }

        static func iconStyle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Icon Style"
            case .ukrainian: "Стиль іконки"
            }
        }

        static func iconStyleDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "How Mikher appears in your menu bar"
            case .ukrainian: "Як Mikher відображається в рядку меню"
            }
        }

        static func popupSize(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Popup Size"
            case .ukrainian: "Розмір вікна"
            }
        }

        static func popupSizeDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Smaller fits more on screen; larger leaves more breathing room."
            case .ukrainian: "Менший вміщує більше елементів; більший додає простору."
            }
        }

        static func sectionData(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Data"
            case .ukrainian: "Дані"
            }
        }

        static func resetAllSettings(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Reset All Settings"
            case .ukrainian: "Скинути всі налаштування"
            }
        }

        static func resetAllSettingsDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Clear all volumes, EQ, and device routings"
            case .ukrainian: "Очистити гучність, еквалайзер та маршрутизацію пристроїв"
            }
        }

        static func resetButton(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Reset"
            case .ukrainian: "Скинути"
            }
        }

        static func resetConfirmTitle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Reset all settings?"
            case .ukrainian: "Скинути всі налаштування?"
            }
        }

        static func cancelButton(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Cancel"
            case .ukrainian: "Скасувати"
            }
        }

        static func resetConfirmMessage(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "This cannot be undone."
            case .ukrainian: "Цю дію неможливо скасувати."
            }
        }

        // Appearance, Size, Icon Style
        static func appearance(_ value: AppearancePreference, in lang: ResolvedLanguage) -> String {
            switch (value, lang) {
            case (.system, .english): "System"
            case (.system, .ukrainian): "Системна"
            case (.light, .english): "Light"
            case (.light, .ukrainian): "Світла"
            case (.dark, .english): "Dark"
            case (.dark, .ukrainian): "Темна"
            }
        }

        static func popupSize(_ value: MenuBarPopupSize, in lang: ResolvedLanguage) -> String {
            switch (value, lang) {
            case (.compact, .english): "Compact"
            case (.compact, .ukrainian): "Компактне"
            case (.comfortable, .english): "Comfortable"
            case (.comfortable, .ukrainian): "Зручне"
            case (.spacious, .english): "Spacious"
            case (.spacious, .ukrainian): "Просторе"
            }
        }

        static func iconStyle(_ value: MenuBarIconStyle, in lang: ResolvedLanguage) -> String {
            switch (value, lang) {
            case (.default, .english): "Default"
            case (.default, .ukrainian): "Стандартна"
            case (.speaker, .english): "Speaker"
            case (.speaker, .ukrainian): "Динамік"
            case (.device, .english): "Device"
            case (.device, .ukrainian): "Пристрій"
            case (.waveform, .english): "Waveform"
            case (.waveform, .ukrainian): "Хвиля"
            case (.equalizer, .english): "Equalizer"
            case (.equalizer, .ukrainian): "Еквалайзер"
            }
        }

        // Audio Tab
        static func sectionVolume(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Volume"
            case .ukrainian: "Гучність"
            }
        }

        static func defaultVolume(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Default Volume"
            case .ukrainian: "Початкова гучність"
            }
        }

        static func defaultVolumeDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Initial volume for new apps"
            case .ukrainian: "Початкова гучність для нових програм"
            }
        }

        static func loudnessCompensation(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Loudness Compensation"
            case .ukrainian: "Тонкомпенсація"
            }
        }

        static func loudnessCompensationDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Boost low frequencies at low volume"
            case .ukrainian: "Підсилювати низькі частоти та вирівнювати гучність на тихому рівні"
            }
        }

        static func sectionDevices(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Devices"
            case .ukrainian: "Пристрої"
            }
        }

        static func lockInputDevice(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Lock Input Device"
            case .ukrainian: "Фіксувати мікрофон"
            }
        }

        static func lockInputDeviceDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Prevent auto-switching when devices connect"
            case .ukrainian: "Не перемикати вхід автоматично при підключенні нових пристроїв"
            }
        }

        static func systemSounds(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "System Sounds"
            case .ukrainian: "Системні звуки"
            }
        }

        static func systemSoundsDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Where alerts and effects play"
            case .ukrainian: "Пристрій відтворення сповіщень та ефектів"
            }
        }

        static func alertVolume(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Alert Volume"
            case .ukrainian: "Гучність сповіщень"
            }
        }

        static func alertVolumeDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Volume for alerts and notifications"
            case .ukrainian: "Гучність системних сигналів і сповіщень"
            }
        }

        // Shortcuts Tab
        static func volumeStep(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Volume Step"
            case .ukrainian: "Крок гучності"
            }
        }

        static func volumeStepDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "How much each keypress changes the volume. Applies to media keys, configured hotkeys, and arrow-key nav in the popup."
            case .ukrainian: "На скільки змінюється гучність за одне натискання для медіаклавіш, гарячих клавіш і стрілок."
            }
        }

        static func volumeStepOption(_ step: VolumeHotkeyStep, in lang: ResolvedLanguage) -> String {
            switch (step, lang) {
            case (.coarse, .english): "Coarse (12.5%)"
            case (.coarse, .ukrainian): "Великий (12.5%)"
            case (.normal, .english): "Normal (6.25%)"
            case (.normal, .ukrainian): "Звичайний (6.25%)"
            case (.fine, .english): "Fine (3.13%)"
            case (.fine, .ukrainian): "Точний (3.13%)"
            case (.extraFine, .english): "Extra-Fine (1.56%)"
            case (.extraFine, .ukrainian): "Надточний (1.56%)"
            }
        }

        static func sectionMediaKeys(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Media Keys"
            case .ukrainian: "Медіаклавіші"
            }
        }

        static func mediaKeysControl(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Media Keys Control"
            case .ukrainian: "Керування медіаклавішами"
            }
        }

        static func mediaKeysControlDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Use F11/F12 (or volume keys) to control Mikher"
            case .ukrainian: "Використовувати F10/F11/F12 (або клавіші гучності) для керування Mikher"
            }
        }

        static func hudStyle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "HUD Style"
            case .ukrainian: "Стиль індикатора (HUD)"
            }
        }

        static func hudStyleDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "How the volume indicator appears"
            case .ukrainian: "Вигляд екранного індикатора гучності"
            }
        }

        static func hudStyleOption(_ style: HUDStyle, in lang: ResolvedLanguage) -> String {
            switch (style, lang) {
            case (.tahoe, .english): "Tahoe"
            case (.tahoe, .ukrainian): "Tahoe"
            case (.classic, .english): "Classic"
            case (.classic, .ukrainian): "Класичний"
            }
        }

        static func sectionHotkeys(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Hotkeys"
            case .ukrainian: "Гарячі клавіші"
            }
        }

        static func shortcutName(_ action: ShortcutAction, in lang: ResolvedLanguage) -> String {
            switch (action, lang) {
            case (.togglePopup, .english): "Toggle Mikher Popup"
            case (.togglePopup, .ukrainian): "Показати/сховати вікно Mikher"
            case (.targetAppVolumeUp, .english): "App Volume Up"
            case (.targetAppVolumeUp, .ukrainian): "Гучніше для активної програми"
            case (.targetAppVolumeDown, .english): "App Volume Down"
            case (.targetAppVolumeDown, .ukrainian): "Тихіше для активної програми"
            case (.targetAppMuteToggle, .english): "App Mute"
            case (.targetAppMuteToggle, .ukrainian): "Вимкнути звук програми"
            }
        }

        static func shortcutDescription(_ action: ShortcutAction, in lang: ResolvedLanguage) -> String {
            switch (action, lang) {
            case (.togglePopup, .english): "Show or hide the menu bar popup"
            case (.togglePopup, .ukrainian): "Відкрити або закрити панель у рядку меню"
            case (.targetAppVolumeUp, .english): "Raise volume for the app playing audio"
            case (.targetAppVolumeUp, .ukrainian): "Збільшити гучність програми, яка зараз відтворює аудіо"
            case (.targetAppVolumeDown, .english): "Lower volume for the app playing audio"
            case (.targetAppVolumeDown, .ukrainian): "Зменшити гучність програми, яка зараз відтворює аудіо"
            case (.targetAppMuteToggle, .english): "Mute or unmute the app playing audio"
            case (.targetAppMuteToggle, .ukrainian): "Вимкнути або увімкнути звук програми, що грає"
            }
        }

        // Accessibility Prompt & Offline Card
        static func grantButton(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Grant"
            case .ukrainian: "Надати"
            }
        }

        static func grantAccessibilityHint(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Registers Mikher in the Accessibility list and opens System Settings."
            case .ukrainian: "Додає Mikher до списку Доступності та відкриває Системні параметри."
            }
        }

        static func grantedPill(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Granted"
            case .ukrainian: "Надано"
            }
        }

        static func accessibilityGrantedMsg(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Access granted — volume keys now control Mikher."
            case .ukrainian: "Доступ надано — клавіші гучності тепер керують Mikher."
            }
        }

        static func accessibilityNeededMsg(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Mikher needs Accessibility to intercept F10 / F11 / F12."
            case .ukrainian: "Mikher потрібен доступ у Доступності для перехоплення F10 / F11 / F12."
            }
        }

        static func mediaKeysOfflineTitle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Media keys offline"
            case .ukrainian: "Медіаклавіші неактивні"
            }
        }

        static func mediaKeysOfflineBody(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "The system disabled Mikher's event tap — usually after a sleep/wake cycle or a main-thread stall. Retry to reinstall it."
            case .ukrainian: "Система вимкнула перехоплення клавіш (зазвичай після режиму сну або затримки). Натисніть «Повторити», щоб відновити."
            }
        }

        static func retryButton(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Retry"
            case .ukrainian: "Повторити"
            }
        }

        static func retryAccessibilityHint(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Reinstalls the media-key event tap."
            case .ukrainian: "Перевстановлює перехоплення медіаклавіш."
            }
        }

        static func mediaKeysOfflineA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Media keys offline. Retry to reinstall the event tap."
            case .ukrainian: "Медіаклавіші неактивні. Натисніть «Повторити», щоб відновити."
            }
        }

        // Updates Tab
        static func sectionUpdates(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Software Updates"
            case .ukrainian: "Оновлення програми"
            }
        }

        static func automaticUpdates(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Automatic updates"
            case .ukrainian: "Автоматичні оновлення"
            }
        }

        static func automaticUpdatesDesc(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Check for new versions automatically"
            case .ukrainian: "Перевіряти наявність нових версій автоматично"
            }
        }

        static func lastChecked(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Last checked"
            case .ukrainian: "Остання перевірка"
            }
        }

        static func checkNow(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Check Now"
            case .ukrainian: "Перевірити зараз"
            }
        }

        static func versionNeverChecked(_ version: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Version \(version) · Never checked"
            case .ukrainian: "Версія \(version) · Ще не перевірялось"
            }
        }

        static func versionCheckedAt(_ version: String, relativeDate: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Version \(version) · \(relativeDate)"
            case .ukrainian: "Версія \(version) · \(relativeDate)"
            }
        }

        // About Tab
        static func aboutVersion(_ short: String, build: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Version \(short) (\(build))"
            case .ukrainian: "Версія \(short) (\(build))"
            }
        }
    }

    // MARK: - Menu Bar Popup

    enum Popup {
        static func reorderHint(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Drag or type a number to set priority"
            case .ukrainian: "Перетягніть або введіть число для пріоритету"
            }
        }

        static func doneReordering(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Done reordering"
            case .ukrainian: "Завершити"
            }
        }

        static func reorderDevices(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Reorder devices"
            case .ukrainian: "Змінити порядок"
            }
        }

        static func settings(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Settings"
            case .ukrainian: "Налаштування"
            }
        }

        static func quit(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Quit"
            case .ukrainian: "Вихід"
            }
        }

        static func quitA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Quit Mikher"
            case .ukrainian: "Вийти з Mikher"
            }
        }

        static func quitHelp(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Quit Mikher (⌘Q)"
            case .ukrainian: "Вийти з Mikher (⌘Q)"
            }
        }

        static func noOutput(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "No Output"
            case .ukrainian: "Немає виводу"
            }
        }

        static func noInput(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "No Input"
            case .ukrainian: "Немає входу"
            }
        }

        static func outputDevices(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Output Devices"
            case .ukrainian: "Пристрої виводу"
            }
        }

        static func inputDevices(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Input Devices"
            case .ukrainian: "Пристрої вводу"
            }
        }

        static func turnOnBluetooth(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Turn on Bluetooth to connect devices"
            case .ukrainian: "Увімкніть Bluetooth, щоб підключати пристрої"
            }
        }

        static func pairedHeader(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Paired"
            case .ukrainian: "Спарені"
            }
        }

        static func connectButton(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Connect"
            case .ukrainian: "Підключити"
            }
        }

        static func localizedBluetoothError(_ message: String, in lang: ResolvedLanguage) -> String {
            switch (message, lang) {
            case (_, .english): message
            case ("Couldn't connect", .ukrainian): "Не вдалося підключити"
            case ("Connection timed out", .ukrainian): "Час підключення вичерпано"
            default: message
            }
        }

        static func noAppsPlaying(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "No apps playing audio"
            case .ukrainian: "Жодна програма не відтворює аудіо"
            }
        }

        static func ignoredEditToManage(_ count: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(count) ignored · edit to manage"
            case .ukrainian: "\(count) \(ukPlural(count, one: "ігнорована", few: "ігноровані", many: "ігнорованих")) · натисніть редагування"
            }
        }

        static func ignoredCount(_ count: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(count) ignored"
            case .ukrainian: "\(count) \(ukPlural(count, one: "ігнорована", few: "ігноровані", many: "ігнорованих"))"
            }
        }

        static func appsHeader(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Apps"
            case .ukrainian: "Програми"
            }
        }

        static func ignoredHeader(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Ignored"
            case .ukrainian: "Ігноровані"
            }
        }

        static func selectParametricEQPanel(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Select an AutoEQ ParametricEQ.txt file"
            case .ukrainian: "Виберіть файл AutoEQ ParametricEQ.txt"
            }
        }

        static func importErrorInvalidFile(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Could not read profile — check file format"
            case .ukrainian: "Не вдалося прочитати профіль — перевірте формат файлу"
            }
        }
    }

    // MARK: - App & Mute & Boost Controls

    enum AppControls {
        static func openApp(_ name: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Open \(name)"
            case .ukrainian: "Відкрити \(name)"
            }
        }

        static func unpinApp(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Unpin app"
            case .ukrainian: "Відкріпити програму"
            }
        }

        static func pinApp(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Pin app"
            case .ukrainian: "Закріпити програму"
            }
        }

        static func stopIgnoring(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Stop ignoring"
            case .ukrainian: "Повернути у список"
            }
        }

        static func ignoreApp(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Ignore app"
            case .ukrainian: "Приховати програму"
            }
        }

        static func equalizer(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Equalizer"
            case .ukrainian: "Еквалайзер"
            }
        }

        static func closeEqualizer(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Close Equalizer"
            case .ukrainian: "Закрити еквалайзер"
            }
        }

        static func mute(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Mute"
            case .ukrainian: "Вимкнути звук"
            }
        }

        static func unmute(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Unmute"
            case .ukrainian: "Увімкнути звук"
            }
        }

        static func muteMic(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Mute microphone"
            case .ukrainian: "Вимкнути мікрофон"
            }
        }

        static func unmuteMic(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Unmute microphone"
            case .ukrainian: "Увімкнути мікрофон"
            }
        }

        static func volumeBoostHelp(_ label: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Volume boost: \(label)"
            case .ukrainian: "Підсилення гучності: \(label)"
            }
        }

        static func volumeBoostA11y(_ label: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Volume boost \(label)"
            case .ukrainian: "Підсилення гучності \(label)"
            }
        }

        static func editVolumePercentage(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Edit volume percentage"
            case .ukrainian: "Змінити відсоток гучності"
            }
        }
    }

    // MARK: - Device Picker & AutoEQ

    enum Device {
        static func systemAudio(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "System Audio"
            case .ukrainian: "Системний звук"
            }
        }

        static func followsDefault(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Follows macOS default"
            case .ukrainian: "За типовим пристроєм macOS"
            }
        }

        static func notAvailableInMulti(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Not available in multi mode"
            case .ukrainian: "Недоступно у мульти-режимі"
            }
        }

        static func selectDevice(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Select"
            case .ukrainian: "Обрати"
            }
        }

        static func singleMode(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Single"
            case .ukrainian: "Один"
            }
        }

        static func multiMode(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Multi"
            case .ukrainian: "Мульти"
            }
        }

        static func devicesCount(_ count: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(count) devices"
            case .ukrainian: "\(count) \(ukPlural(count, one: "пристрій", few: "пристрої", many: "пристроїв"))"
            }
        }

        static func multiSubtitleCount(_ count: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Multi · \(count) devices"
            case .ukrainian: "Мульти · \(devicesCount(count, in: .ukrainian))"
            }
        }

        static func multiSubtitleNamed(_ name: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Multi · \(name)"
            case .ukrainian: "Мульти · \(name)"
            }
        }

        static func autoEQOff(_ profileName: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(profileName) (off)"
            case .ukrainian: "\(profileName) (вимк.)"
            }
        }

        static func autoEQCorrection(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "AutoEQ correction"
            case .ukrainian: "Корекція AutoEQ"
            }
        }

        static func closeAutoEQ(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Close AutoEQ"
            case .ukrainian: "Закрити AutoEQ"
            }
        }
    }

    // MARK: - Device Edit & Inspector

    enum DeviceEdit {
        static func defaultBadge(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "DEFAULT"
            case .ukrainian: "ТИПОВИЙ"
            }
        }

        static func collapseDetails(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Collapse device details"
            case .ukrainian: "Згорнути деталі пристрою"
            }
        }

        static func expandDetails(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Expand device details"
            case .ukrainian: "Розгорнути деталі пристрою"
            }
        }

        static func changeIcon(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Change icon"
            case .ukrainian: "Змінити іконку"
            }
        }

        static func cannotHideDefault(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Cannot hide the default device"
            case .ukrainian: "Не можна сховати типовий пристрій"
            }
        }

        static func showInMainView(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Show in main view"
            case .ukrainian: "Показувати у списку"
            }
        }

        static func hideFromMainView(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Hide from main view"
            case .ukrainian: "Сховати зі списку"
            }
        }

        static func deviceInspector(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Device inspector"
            case .ukrainian: "Інспектор пристрою"
            }
        }

        static func closeDeviceInspector(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Close device inspector"
            case .ukrainian: "Закрити інспектор"
            }
        }

        static func openDeviceInspector(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Open device inspector"
            case .ukrainian: "Відкрити інспектор пристрою"
            }
        }

        static func editPriorityPosition(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Edit priority position"
            case .ukrainian: "Змінити позицію пріоритету"
            }
        }
    }

    enum Inspector {
        static func transport(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Transport"
            case .ukrainian: "Підключення"
            }
        }

        static func sampleRate(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Sample rate"
            case .ukrainian: "Дискретизація"
            }
        }

        static func format(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Format"
            case .ukrainian: "Формат"
            }
        }

        static func deviceID(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Device ID"
            case .ukrainian: "ID пристрою"
            }
        }

        static func copied(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Copied"
            case .ukrainian: "Скопійовано"
            }
        }

        static func copyDeviceID(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Copy device ID"
            case .ukrainian: "Копіювати ID пристрою"
            }
        }

        static func deviceIDCopied(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Device ID copied"
            case .ukrainian: "ID пристрою скопійовано"
            }
        }

        static func sampleRateA11y(_ rate: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Sample rate: \(rate). Activate to change."
            case .ukrainian: "Частота дискретизації: \(rate). Натисніть, щоб змінити."
            }
        }

        static func sampleRateRefused(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Couldn't change sample rate. The device refused."
            case .ukrainian: "Не вдалося змінити частоту. Пристрій відхилив запит."
            }
        }

        static func autoTier(_ tierName: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Auto: \(tierName)"
            case .ukrainian: "Авто: \(tierName)"
            }
        }

        static func autoTierA11y(_ tierName: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Auto-detected volume control: \(tierName)"
            case .ukrainian: "Автоматично визначене керування гучністю: \(tierName)"
            }
        }

        static func useSoftwareVolume(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Use Mikher's software volume"
            case .ukrainian: "Програмна гучність Mikher"
            }
        }

        static func softwareToggleHelp(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Turn on only if the volume slider doesn't work. Mikher remembers this for each device."
            case .ukrainian: "Увімкніть, якщо повзунок гучності не працює. Mikher запам'ятовує це для кожного пристрою."
            }
        }

        static func tierName(_ tier: VolumeControlTier, in lang: ResolvedLanguage) -> String {
            switch (tier, lang) {
            case (.hardware, .english): "Hardware"
            case (.hardware, .ukrainian): "Апаратний"
            case (.ddc, .english): "DDC"
            case (.ddc, .ukrainian): "DDC"
            case (.software, .english): "Software"
            case (.software, .ukrainian): "Програмний"
            }
        }

        static func transportName(_ transport: TransportType, in lang: ResolvedLanguage) -> String {
            switch (transport, lang) {
            case (.builtIn, .english): "Built-in"
            case (.builtIn, .ukrainian): "Вбудований"
            case (.usb, _): "USB"
            case (.bluetooth, _): "Bluetooth"
            case (.bluetoothLE, _): "Bluetooth LE"
            case (.airPlay, _): "AirPlay"
            case (.hdmi, _): "HDMI"
            case (.virtual, .english): "Virtual"
            case (.virtual, .ukrainian): "Віртуальний"
            default:
                switch lang {
                case .english: "Other"
                case .ukrainian: "Інше"
                }
            }
        }

        static func bitPCM(_ bits: UInt32, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(bits)-bit PCM"
            case .ukrainian: "\(bits)-біт PCM"
            }
        }

        static func khz(_ formattedNumber: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(formattedNumber) kHz"
            case .ukrainian: "\(formattedNumber) кГц"
            }
        }

        static func hogModeOwner(_ owner: pid_t, processName: String?, in lang: ResolvedLanguage) -> String {
            if let processName, !processName.isEmpty {
                switch lang {
                case .english: return "In exclusive use by \(processName) (PID \(owner))"
                case .ukrainian: return "Ексклюзивно використовує \(processName) (PID \(owner))"
                }
            }
            switch lang {
            case .english: return "In exclusive use by PID \(owner)"
            case .ukrainian: return "Ексклюзивно використовує PID \(owner)"
            }
        }
    }

    // MARK: - Device Icons

    enum DeviceIcons {
        static func suggested(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Suggested"
            case .ukrainian: "Рекомендовані"
            }
        }

        static func searchIcons(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Search icons"
            case .ukrainian: "Пошук іконок"
            }
        }

        static func noMatchingIcons(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "No matching icons"
            case .ukrainian: "Іконок не знайдено"
            }
        }

        static func restoreDefault(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Restore Default"
            case .ukrainian: "Відновити типову"
            }
        }

        static func categoryName(_ rawName: String, in lang: ResolvedLanguage) -> String {
            guard lang == .ukrainian else { return rawName }
            switch rawName {
            case "Headphones & Earbuds": return "Навушники та вкладки"
            case "Speakers": return "Динаміки"
            case "Computers & Displays": return "Комп'ютери та дисплеї"
            case "Microphones": return "Мікрофони"
            case "Connectors & Other": return "Роз'єми та інше"
            default: return rawName
            }
        }

        /// Additional Ukrainian search keywords mapped by English catalog keyword.
        static let ukKeywordMap: [String: [String]] = [
            "headphones": ["навушники"],
            "earbuds": ["навушники", "вкладки"],
            "speaker": ["динамік", "колонка"],
            "speakers": ["динаміки", "колонки"],
            "stereo": ["стерео"],
            "monitor": ["монітор", "дисплей"],
            "display": ["дисплей", "монітор", "екран"],
            "displays": ["дисплеї", "монітори"],
            "screen": ["екран"],
            "tv": ["телевізор", "тв"],
            "television": ["телевізор"],
            "laptop": ["ноутбук"],
            "desktop": ["комп'ютер", "десктоп"],
            "mic": ["мікрофон"],
            "microphone": ["мікрофон"],
            "headset": ["гарнітура"],
            "webcam": ["вебкамера", "камера"],
            "camera": ["камера"],
            "cable": ["кабель", "провід"],
            "wireless": ["бездротовий"],
            "game": ["гра", "ігровий"],
            "controller": ["геймпад", "контролер"],
            "car": ["авто", "машина"],
            "guitar": ["гітара"],
            "piano": ["піаніно", "клавіатура"],
            "mixer": ["мікшер"],
            "music": ["музика"],
            "phone": ["телефон"],
            "tablet": ["планшет"],
        ]
    }

    // MARK: - Equalizer

    enum EQ {
        static func eq(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "EQ"
            case .ukrainian: "EQ"
            }
        }

        static func hz(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Hz"
            case .ukrainian: "Гц"
            }
        }

        static func dBUnit(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "dB"
            case .ukrainian: "дБ"
            }
        }

        static func preset(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Preset"
            case .ukrainian: "Пресет"
            }
        }

        static func custom(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Custom"
            case .ukrainian: "Власний"
            }
        }

        static func myPresets(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "My Presets"
            case .ukrainian: "Мої пресети"
            }
        }

        static func saveAsPresetHelp(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Save current EQ as preset"
            case .ukrainian: "Зберегти поточний EQ як пресет"
            }
        }

        static func saveAsPresetA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Save current EQ curve as a new preset"
            case .ukrainian: "Зберегти поточну криву EQ як новий пресет"
            }
        }

        static func presetNamePlaceholder(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Preset name"
            case .ukrainian: "Назва пресета"
            }
        }

        static func savePreset(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Save preset"
            case .ukrainian: "Зберегти пресет"
            }
        }

        static func confirmSavePreset(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Confirm save preset"
            case .ukrainian: "Підтвердити збереження пресета"
            }
        }

        static func cancel(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Cancel"
            case .ukrainian: "Скасувати"
            }
        }

        static func cancelSavingPreset(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Cancel saving preset"
            case .ukrainian: "Скасувати збереження пресета"
            }
        }

        static func renamePreset(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Rename preset"
            case .ukrainian: "Перейменувати пресет"
            }
        }

        static func renameCurrentPresetA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Rename current preset"
            case .ukrainian: "Перейменувати поточний пресет"
            }
        }

        static func confirmRename(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Confirm rename"
            case .ukrainian: "Підтвердити перейменування"
            }
        }

        static func confirmRenameA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Confirm rename preset"
            case .ukrainian: "Підтвердити перейменування пресета"
            }
        }

        static func cancelRenameA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Cancel renaming preset"
            case .ukrainian: "Скасувати перейменування пресета"
            }
        }

        static func deletePreset(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Delete preset"
            case .ukrainian: "Видалити пресет"
            }
        }

        static func deletePresetA11y(_ name: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Delete preset \(name)"
            case .ukrainian: "Видалити пресет \(name)"
            }
        }

        static func categoryTitle(_ category: EQPreset.Category, in lang: ResolvedLanguage) -> String {
            switch (category, lang) {
            case (.utility, .english): "Utility"
            case (.utility, .ukrainian): "Базові"
            case (.speech, .english): "Speech"
            case (.speech, .ukrainian): "Мовлення"
            case (.listening, .english): "Listening"
            case (.listening, .ukrainian): "Прослуховування"
            case (.music, .english): "Music"
            case (.music, .ukrainian): "Музика"
            case (.media, .english): "Media"
            case (.media, .ukrainian): "Медіа"
            }
        }

        static func presetName(_ preset: EQPreset, in lang: ResolvedLanguage) -> String {
            guard lang == .ukrainian else { return preset.name }
            switch preset {
            case .flat: return "Рівний"
            case .bassBoost: return "Більше басу"
            case .bassCut: return "Менше басу"
            case .trebleBoost: return "Більше високих"
            case .vocalClarity: return "Чіткість вокалу"
            case .podcast: return "Подкаст"
            case .spokenWord: return "Голос / Аудіокниги"
            case .loudness: return "Тонкомпенсація"
            case .lateNight: return "Нічний режим"
            case .smallSpeakers: return "Малі динаміки"
            case .rock: return "Рок"
            case .pop: return "Поп"
            case .electronic: return "Електроніка"
            case .jazz: return "Джаз"
            case .classical: return "Класика"
            case .hipHop: return "Хіп-хоп"
            case .rnb: return "R&B"
            case .deep: return "Глибокий бас"
            case .acoustic: return "Акустика"
            case .movie: return "Кіно"
            }
        }
    }

    // MARK: - AutoEQ Search Panel

    enum AutoEQ {
        static func imported(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Imported"
            case .ukrainian: "Імпортовано"
            }
        }

        static func noCorrectionActive(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "No correction active"
            case .ukrainian: "Корекцію не вибрано"
            }
        }

        static func searchOrFavoriteBelow(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Search or pick a favorite below"
            case .ukrainian: "Знайдіть або оберіть з улюблених нижче"
            }
        }

        static func emptyStateA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "No correction active. Search or pick a favorite below."
            case .ukrainian: "Корекцію не вибрано. Знайдіть або оберіть з улюблених нижче."
            }
        }

        static func loadingProfile(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Loading profile..."
            case .ukrainian: "Завантаження профілю..."
            }
        }

        static func removeFromFavorites(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Remove from favorites"
            case .ukrainian: "Прибрати з улюблених"
            }
        }

        static func addToFavorites(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Add to favorites"
            case .ukrainian: "Додати до улюблених"
            }
        }

        static func removeCorrectionProfile(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Remove correction profile"
            case .ukrainian: "Видалити профіль корекції"
            }
        }

        static func removeCorrectionProfileHint(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Returns to no correction state"
            case .ukrainian: "Скидає активний профіль корекції"
            }
        }

        static func correctionToggle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Correction"
            case .ukrainian: "Корекція"
            }
        }

        static func preampToggle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Preamp"
            case .ukrainian: "Передпідсил."
            }
        }

        static func on(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "On"
            case .ukrainian: "Увімк."
            }
        }

        static func off(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Off"
            case .ukrainian: "Вимк."
            }
        }

        static func correctionProfileA11y(_ name: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(name) correction profile"
            case .ukrainian: "Профіль корекції \(name)"
            }
        }

        static func searchHeadphones(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Search headphones..."
            case .ukrainian: "Пошук навушників..."
            }
        }

        static func searchHeadphonesA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Search headphones"
            case .ukrainian: "Пошук навушників"
            }
        }

        static func clearSearch(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Clear search"
            case .ukrainian: "Очистити пошук"
            }
        }

        static func loadingCatalog(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Loading headphone catalog..."
            case .ukrainian: "Завантаження каталогу навушників..."
            }
        }

        static func typeToSearch(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Type to search headphones"
            case .ukrainian: "Введіть назву навушників"
            }
        }

        static func favoritesHeader(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "FAVORITES"
            case .ukrainian: "УЛЮБЛЕНІ"
            }
        }

        static func noProfilesFound(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "No profiles found"
            case .ukrainian: "Профілів не знайдено"
            }
        }

        static func importParametricEQ(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Import ParametricEQ.txt..."
            case .ukrainian: "Імпортувати ParametricEQ.txt..."
            }
        }

        static func importCustomProfileA11y(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Import custom profile"
            case .ukrainian: "Імпортувати власний профіль"
            }
        }

        static func importCustomProfileHint(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Opens file picker for ParametricEQ.txt files"
            case .ukrainian: "Відкриває вибір файлу ParametricEQ.txt"
            }
        }

        static func showingResults(_ shown: Int, total: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Showing \(shown) of \(total) results"
            case .ukrainian: "Показано \(shown) із \(total)"
            }
        }

        static func totalResults(_ total: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(total) results"
            case .ukrainian: "\(total) \(ukPlural(total, one: "результат", few: "результати", many: "результатів"))"
            }
        }

        static func applyProfileHint(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Apply this correction profile"
            case .ukrainian: "Застосувати цей профіль корекції"
            }
        }

        static func failedToLoad(_ name: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Failed to load \(name)"
            case .ukrainian: "Не вдалося завантажити \(name)"
            }
        }

        static func localizedCatalogError(_ message: String, in lang: ResolvedLanguage) -> String {
            guard lang == .ukrainian else { return message }
            if message == "Failed to fetch catalog" {
                return "Не вдалося завантажити каталог"
            }
            if message == "Invalid catalog data" {
                return "Некоректні дані каталогу"
            }
            let prefix = "Network error: "
            if message.hasPrefix(prefix) {
                return "Помилка мережі: \(message.dropFirst(prefix.count))"
            }
            return message
        }
    }

    // MARK: - Permissions

    enum Permission {
        static func audioCaptureRequired(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Audio capture access required"
            case .ukrainian: "Потрібен дозвіл на захоплення аудіо"
            }
        }

        static func enableInSystemSettings(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Enable in System Settings → Privacy & Security → Screen & System Audio Recording"
            case .ukrainian: "Увімкніть у Системних параметрах → Приватність і безпека → Запис екрана та системного аудіо"
            }
        }

        static func openSystemSettings(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Open System Settings"
            case .ukrainian: "Відкрити параметри"
            }
        }

        static func grantAccess(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Grant Access"
            case .ukrainian: "Надати доступ"
            }
        }
    }

    // MARK: - HUD & Accessibility

    enum HUD {
        static func muted(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Muted"
            case .ukrainian: "Без звуку"
            }
        }

        static func unmuted(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Unmuted"
            case .ukrainian: "Звук увімкнено"
            }
        }

        static func volumePercent(_ percent: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Volume \(percent) percent"
            case .ukrainian: "Гучність \(percent) відсотків"
            }
        }

        static func unknownDevice(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Unknown device"
            case .ukrainian: "Невідомий пристрій"
            }
        }

        static func deviceMuted(_ device: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(device), muted"
            case .ukrainian: "\(device), без звуку"
            }
        }

        static func deviceMutedPercent(device: String, percent: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(device), muted, volume at \(percent) percent"
            case .ukrainian: "\(device), без звуку, гучність \(percent) відсотків"
            }
        }

        static func deviceVolumePercent(device: String, percent: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(device), volume \(percent) percent"
            case .ukrainian: "\(device), гучність \(percent) відсотків"
            }
        }

        static func notControlledYet(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Mikher isn't controlling this app yet"
            case .ukrainian: "Mikher ще не керує цією програмою"
            }
        }

        static func notControlledByMikher(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Not controlled by Mikher"
            case .ukrainian: "Не керується Mikher"
            }
        }

        static func perAppVolumeA11y(title: String, percent: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(title), volume \(percent) percent"
            case .ukrainian: "\(title), гучність \(percent) відсотків"
            }
        }

        static func perAppMutedA11y(title: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(title), muted"
            case .ukrainian: "\(title), без звуку"
            }
        }

        static func perAppUnmutedA11y(title: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(title), unmuted"
            case .ukrainian: "\(title), звук увімкнено"
            }
        }

        static func perAppNotControlledA11y(title: String, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(title), not controlled by Mikher"
            case .ukrainian: "\(title), не керується Mikher"
            }
        }
    }

    // MARK: - System Notifications

    enum Notifications {
        static func defaultOutput(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Default Output"
            case .ukrainian: "Типовий вивід"
            }
        }

        static func reconnectedTitle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Audio Device Reconnected"
            case .ukrainian: "Аудіопристрій перепідключено"
            }
        }

        static func reconnectedBody(device: String, count: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\"\(device)\" is back. \(count) app(s) switched back."
            case .ukrainian: "«\(device)» знову доступний. \(count) \(ukPlural(count, one: "програма повернулася", few: "програми повернулися", many: "програм повернулися")) назад."
            }
        }

        static func disconnectedTitle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Audio Device Disconnected"
            case .ukrainian: "Аудіопристрій відключено"
            }
        }

        static func disconnectedBody(device: String, fallback: String, count: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\"\(device)\" disconnected. \(count) app(s) switched to \(fallback)"
            case .ukrainian: "«\(device)» відключено. \(count) \(ukPlural(count, one: "програму перемкнуто", few: "програми перемкнуто", many: "програм перемкнуто")) на \(fallback)"
            }
        }

        static func defaultChangedTitle(_ lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "Default Audio Device Changed"
            case .ukrainian: "Типовий аудіопристрій змінено"
            }
        }

        static func defaultChangedBody(device: String, count: Int, in lang: ResolvedLanguage) -> String {
            switch lang {
            case .english: "\(count) app(s) switched to \"\(device)\""
            case .ukrainian: "\(count) \(ukPlural(count, one: "програма перемкнулася", few: "програми перемкнулися", many: "програм перемкнулися")) на «\(device)»"
            }
        }
    }
}
