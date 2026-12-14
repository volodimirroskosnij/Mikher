# Mikher

Menu bar audio mixer and DSP controller for macOS 14.0+ (Universal Binary: Apple Silicon `arm64` & Intel `x86_64`).

## Features
- **Per-app volume, boost & mute**: Control individual app levels (`0–100%` + `1x–4x` boost with soft limiter) and monitor real-time VU meters.
- **Audio routing & Multi-Output**: Route apps to specific output devices, follow system priority order, or mirror across multiple devices simultaneously.
- **10-band EQ & AutoEQ**: Per-app 10-band graphic EQ with built-in/custom presets plus AutoEQ headphone profiles and `ParametricEQ.txt` import.
- **Loudness & leveling**: ISO 226:2023 loudness compensation and dynamic ITU-R BS.1770 loudness equalization.
- **Hardware, Software & DDC volume control**: Supports native CoreAudio hardware volume, per-tap software gain, and monitor DDC/CI volume on both Apple Silicon (`IOAVService`) and Intel (`IOFramebuffer` / `IOI2CInterface`).
- **Media keys, HUD & shortcuts**: Intercept `F10`/`F11`/`F12` with Tahoe or Classic HUD, custom global hotkeys, and `mikher://` URL actions.

## Requirements
- **OS**: macOS 14.0 Sonoma or newer *(per-app audio tapping uses CoreAudio Process Taps on macOS 14.2+; device-level controls, priority routing, DDC, and shortcuts work on 14.0+)*.
- **Architecture**: Universal (`arm64` + `x86_64`).
- **Build tools**: Xcode 16+.

## Building & Testing
```bash
# Build Universal Release (arm64 + x86_64)
xcodebuild build -project FineTune.xcodeproj -scheme FineTune -configuration Release -destination 'generic/platform=macOS'

# Run unit tests
xcodebuild test -project FineTune.xcodeproj -scheme FineTune -destination 'platform=macOS'
```

## URL Scheme
Supported actions under `mikher://`:
- `mikher://set-volumes?app=<bundleID>&volume=<0-100>`
- `mikher://step-volume?app=<bundleID>&direction=up|down`
- `mikher://set-mute?app=<bundleID>&muted=true|false`
- `mikher://toggle-mute?app=<bundleID>`
- `mikher://set-device?app=<bundleID>&device=<uid|default>`
- `mikher://reset`
