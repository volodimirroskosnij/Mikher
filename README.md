# Mikher

Аудіомікшер та DSP-контролер у меню-барі для macOS 14.0+ (Universal Binary: Apple Silicon `arm64` та Intel `x86_64`).

## Основні можливості
- **Гучність для кожної програми**: регулювання рівня (`0–100%`), підсилення `1x–4x` з м'яким лімітером, mute та VU-індикатори в реальному часі.
- **Маршрутизація та Multi-Output**: окремий пристрій виводу для кожної програми, автоматичні пріоритети й одночасний вивід на кілька пристроїв.
- **10-смуговий еквалайзер і AutoEQ**: пресети еквалайзера для програм, профілі навушників AutoEQ та імпорт `ParametricEQ.txt`.
- **Тонкомпенсація та вирівнювання**: ISO 226:2023 і динамічне вирівнювання гучності (ITU-R BS.1770).
- **Пристрої та монітори (DDC/CI)**: апаратна гучність CoreAudio, програмне підсилення і DDC-керування на Apple Silicon (`IOAVService`) та Intel (`IOFramebuffer` / `IOI2CInterface`).
- **Медіаклавіші та швидкі дії**: перехоплення `F10`/`F11`/`F12` із Tahoe/Classic HUD, глобальні гарячі клавіші та `mikher://` URL-команди.
- **Мова інтерфейсу**: миттєве перемикання між **Українською**, **English** і системною мовою macOS.

## Вимоги
- **macOS**: 14.0 Sonoma або новіша *(перехоплення аудіо окремих програм працює на macOS 14.2+ через CoreAudio Process Taps; керування пристроями, пріоритетами, DDC і гарячі клавіші доступні з 14.0+)*.
- **Архітектура**: Universal (`arm64` + `x86_64`).
- **Збірка**: Xcode 16+.

## Збірка та тести
```bash
# Universal Release (arm64 + x86_64)
xcodebuild build -project FineTune.xcodeproj -scheme FineTune -configuration Release -destination 'generic/platform=macOS'

# Юніт-тести
xcodebuild test -project FineTune.xcodeproj -scheme FineTune -destination 'platform=macOS'
```

## URL-схема (`mikher://`)
- `mikher://set-volumes?app=<bundleID>&volume=<0-100>`
- `mikher://step-volume?app=<bundleID>&direction=up|down`
- `mikher://set-mute?app=<bundleID>&muted=true|false`
- `mikher://toggle-mute?app=<bundleID>`
- `mikher://set-device?app=<bundleID>&device=<uid|default>`
- `mikher://reset`
