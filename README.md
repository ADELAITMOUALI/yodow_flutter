# YoDow Flutter – Build Guide

## Architecture

```
Kivy/Python  →  Flutter (Dart)
yt-dlp       →  youtube_explode_dart  (pure Dart, no Python needed)
KivyMD UI    →  Material 3 (Flutter)
```

No Python backend required. `youtube_explode_dart` handles everything
yt-dlp did: metadata fetching, stream selection, and URL resolution.

---

## Prerequisites

| Tool          | Version     | Install                              |
|---------------|-------------|--------------------------------------|
| Flutter SDK   | ≥ 3.19      | https://flutter.dev/docs/get-started |
| Android SDK   | API 21+     | via Android Studio                   |
| Java JDK      | 17          | https://adoptium.net                 |

---

## 1 – Clone / copy this project

```bash
# Copy the yodow_flutter/ folder to your machine
cd yodow_flutter
```

## 2 – Get dependencies

```bash
flutter pub get
```

## 3 – Connect a device (or start emulator)

```bash
# List devices
flutter devices

# Or start an emulator
flutter emulators --launch <emulator_id>
```

## 4 – Run in debug mode

```bash
flutter run
```

## 5 – Build release APK

```bash
flutter build apk --release --split-per-abi
```

Output APKs will be at:
```
build/app/outputs/flutter-apk/
  app-arm64-v8a-release.apk   ← modern phones (recommended)
  app-armeabi-v7a-release.apk ← older 32-bit devices
  app-x86_64-release.apk      ← emulators
```

## 6 – Install on device

```bash
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## Minimum SDK setup (android/app/build.gradle)

Make sure these values are set:

```gradle
android {
    compileSdk 34
    defaultConfig {
        minSdk 21          // Android 5.0+
        targetSdk 34
    }
}
```

---

## Notes on stream quality

`youtube_explode_dart` returns **muxed streams** (video + audio in one file,
up to 720p) without needing ffmpeg.  
For 1080p+, separate video/audio streams would need to be merged — this
requires bundling ffmpeg via `ffmpeg_kit_flutter`, which you can add later:

```yaml
# pubspec.yaml (optional 1080p upgrade)
ffmpeg_kit_flutter: ^6.0.3
```

---

## Project structure

```
lib/
├── main.dart                   App entry, theme, permissions
├── models/
│   └── download_item.dart      VideoInfo, DownloadItem, DownloadStatus
├── services/
│   └── downloader_service.dart youtube_explode_dart + Dio engine
├── providers/
│   └── download_provider.dart  State management (ChangeNotifier)
├── screens/
│   ├── home_screen.dart        Main screen
│   └── settings_screen.dart    Settings
└── widgets/
    └── queue_item_tile.dart    Queue row widget
```
