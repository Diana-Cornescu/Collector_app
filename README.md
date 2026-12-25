# Collector

One place to capture everything that needs or wants doing. A personal Android app, built with Flutter and a local SQLite database (Drift), that works fully offline.

Why it exists and what it covers: [docs/scoping.md](docs/scoping.md). How the project is run: [CLAUDE.md](CLAUDE.md).

## Set up on a new computer

1. Install [Flutter](https://docs.flutter.dev/get-started/install) 3.50.4 or newer (`flutter upgrade` updates an older one) and [Android Studio](https://developer.android.com/studio).
2. Run `flutter doctor` and fix anything it reports under "Flutter" or "Android toolchain".
3. In the project folder, run `flutter pub get`.
4. To build the real version, restore your saved `.collector-signing` folder into your user folder (`C:\Users\<you>` on Windows). Only if you have never had one, create it with `dart run tool/create_signing_key.dart`.

## Everyday commands

Run these in PowerShell, in the project folder, with the phone plugged in and USB debugging on.

| To | Run |
|---|---|
| Run the tests | `flutter test` |
| Run the development version (Collector Dev) | `flutter run` |
| Build the real version | `flutter build apk --release` |
| Install or update the real version | `& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-release.apk` |
| Regenerate code after changing the database | `dart run build_runner build` |

**Do not use `flutter install` for the real version.** It uninstalls the old app first, which deletes everything saved in it. `flutter run --release` can do the same if an update fails to install.
