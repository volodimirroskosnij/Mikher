// FineTuneTests/URLHandlerTests.swift
import Testing
import AppKit
import AudioToolbox
@testable import FineTune

@MainActor
private final class MockURLHandlerEngine: URLHandlerEngine {
    var apps: [AudioApp] = []
    var outputDevices: [AudioDevice] = []
    let settingsManager: SettingsManager

    var activeVolumes: [pid_t: Float] = [:]
    var activeMutes: [pid_t: Bool] = [:]
    var activeDevices: [pid_t: String?] = [:]
    var inactiveVolumes: [String: Float] = [:]
    var inactiveMutes: [String: Bool] = [:]
    var inactiveDevices: [String: String?] = [:]

    init(settingsManager: SettingsManager) {
        self.settingsManager = settingsManager
    }

    func setVolume(for app: AudioApp, to volume: Float) {
        activeVolumes[app.id] = volume
    }

    func getVolume(for app: AudioApp) -> Float {
        activeVolumes[app.id] ?? 1.0
    }

    func setMute(for app: AudioApp, to muted: Bool) {
        activeMutes[app.id] = muted
    }

    func getMute(for app: AudioApp) -> Bool {
        activeMutes[app.id] ?? false
    }

    func setDevice(for app: AudioApp, deviceUID: String?) {
        activeDevices[app.id] = deviceUID
    }

    func setVolumeForInactive(identifier: String, to volume: Float) {
        inactiveVolumes[identifier] = volume
    }

    func setMuteForInactive(identifier: String, to muted: Bool) {
        inactiveMutes[identifier] = muted
    }

    func getMuteForInactive(identifier: String) -> Bool {
        inactiveMutes[identifier] ?? false
    }

    func setDeviceRoutingForInactive(identifier: String, deviceUID: String?) {
        inactiveDevices[identifier] = deviceUID
    }
}

@Suite("URLHandler — mikher:// and finetune:// actions")
@MainActor
struct URLHandlerTests {
    private func makeHarness() -> (URLHandler, MockURLHandlerEngine) {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("URLHandlerTests-\(UUID().uuidString)")
        let settings = SettingsManager(directory: tempDir)
        let engine = MockURLHandlerEngine(settingsManager: settings)
        let icon = NSImage()
        engine.apps = [
            AudioApp(id: 101, processObjectIDs: [10], name: "Spotify", icon: icon, bundleID: "com.spotify.client"),
            AudioApp(id: 202, processObjectIDs: [20], name: "Safari", icon: icon, bundleID: "com.apple.Safari")
        ]
        engine.outputDevices = [
            AudioDevice(id: AudioDeviceID(1), uid: "uid-speakers", name: "Speakers", icon: nil, supportsAutoEQ: false),
            AudioDevice(id: AudioDeviceID(2), uid: "uid-headphones", name: "Headphones", icon: nil, supportsAutoEQ: true)
        ]
        return (URLHandler(audioEngine: engine), engine)
    }

    @Test("Accepts mikher:// and legacy finetune:// schemes, ignores others")
    func schemeHandling() {
        let (handler, engine) = makeHarness()

        handler.handleURL(URL(string: "https://example.com/set-volumes?app=com.spotify.client&volume=10")!)
        #expect(engine.activeVolumes.isEmpty)

        handler.handleURL(URL(string: "mikher://set-volumes?app=com.spotify.client&volume=50")!)
        #expect(engine.activeVolumes[101] == 0.5)

        handler.handleURL(URL(string: "finetune://set-volumes?app=com.apple.Safari&volume=25")!)
        #expect(engine.activeVolumes[202] == 0.25)
    }

    @Test("set-volumes routes active & inactive apps and rejects out-of-range values")
    func setVolumesValidation() {
        let (handler, engine) = makeHarness()

        handler.handleURL(URL(string: "mikher://set-volumes?app=com.spotify.client&volume=80&app=com.offline.app&volume=40&app=com.apple.Safari&volume=150&app=com.trailing")!)

        #expect(engine.activeVolumes[101] == 0.8)
        #expect(engine.inactiveVolumes["com.offline.app"] == 0.4)
        #expect(engine.activeVolumes[202] == nil)
        #expect(engine.inactiveVolumes["com.trailing"] == nil)
    }

    @Test("step-volume applies 5% slider curve delta via VolumeMapping")
    func stepVolumeUpAndDown() {
        let (handler, engine) = makeHarness()
        let spotify = engine.apps[0]
        engine.activeVolumes[spotify.id] = VolumeMapping.sliderToGain(0.5)

        handler.handleURL(URL(string: "mikher://step-volume?app=com.spotify.client&direction=up")!)
        let steppedUp = VolumeMapping.gainToSlider(engine.activeVolumes[spotify.id] ?? 0)
        #expect(abs(steppedUp - 0.55) < 1e-4)

        handler.handleURL(URL(string: "mikher://step-volume?app=com.spotify.client&direction=-")!)
        let steppedDown = VolumeMapping.gainToSlider(engine.activeVolumes[spotify.id] ?? 0)
        #expect(abs(steppedDown - 0.50) < 1e-4)
    }

    @Test("set-mute and toggle-mute handle both active and inactive apps")
    func muteAndToggleMute() {
        let (handler, engine) = makeHarness()

        handler.handleURL(URL(string: "mikher://set-mute?app=com.spotify.client&muted=yes&app=com.inactive&muted=1")!)
        #expect(engine.activeMutes[101] == true)
        #expect(engine.inactiveMutes["com.inactive"] == true)

        handler.handleURL(URL(string: "mikher://toggle-mute?app=com.spotify.client&app=com.inactive")!)
        #expect(engine.activeMutes[101] == false)
        #expect(engine.inactiveMutes["com.inactive"] == false)
    }

    @Test("set-device validates known UID, supports default, and routes inactive apps")
    func setDeviceValidationAndInactive() {
        let (handler, engine) = makeHarness()

        handler.handleURL(URL(string: "mikher://set-device?app=com.spotify.client&device=uid-unknown")!)
        #expect(engine.activeDevices[101] == nil)

        handler.handleURL(URL(string: "mikher://set-device?app=com.spotify.client&device=uid-headphones")!)
        #expect(engine.activeDevices[101] == "uid-headphones")

        handler.handleURL(URL(string: "mikher://set-device?app=com.spotify.client&device=default")!)
        #expect(engine.activeDevices.keys.contains(101))
        #expect(engine.activeDevices[101]! == nil)

        handler.handleURL(URL(string: "mikher://set-device?app=com.offline.app&device=uid-speakers")!)
        #expect(engine.inactiveDevices["com.offline.app"] == "uid-speakers")
    }

    @Test("reset restores unity volume and unmutes target or all apps")
    func resetActions() {
        let (handler, engine) = makeHarness()
        engine.activeVolumes[101] = 0.2
        engine.activeMutes[101] = true
        engine.activeVolumes[202] = 0.3
        engine.activeMutes[202] = true

        handler.handleURL(URL(string: "mikher://reset?app=com.spotify.client&app=com.offline.app")!)
        #expect(engine.activeVolumes[101] == 1.0)
        #expect(engine.activeMutes[101] == false)
        #expect(engine.inactiveVolumes["com.offline.app"] == 1.0)
        #expect(engine.inactiveMutes["com.offline.app"] == false)
        #expect(engine.activeVolumes[202] == 0.3)

        handler.handleURL(URL(string: "mikher://reset")!)
        #expect(engine.activeVolumes[202] == 1.0)
        #expect(engine.activeMutes[202] == false)
    }
}
