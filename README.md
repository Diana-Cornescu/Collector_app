# Collector

One place to capture everything that needs or wants doing. A personal Android app, built with Flutter and a local SQLite database (Drift), that works fully offline.

Why it exists and what it covers: [docs/scoping.md](docs/scoping.md). How the project is run: [CLAUDE.md](CLAUDE.md).

## Set up on a new computer

1. Install [Flutter](https://docs.flutter.dev/get-started/install) 3.50.4 or newer (`flutter upgrade` updates an older one) and [Android Studio](https://developer.android.com/studio).
2. Run `flutter doctor` and fix anything it reports under "Flutter" or "Android toolchain".
3. In the project folder, run `flutter pub get`.

## Set up the Windows window

This runs the development version in a window on your computer, so you don't need the phone for most checks.

1. In the Visual Studio Installer, add the "Desktop development with C++" workload.
2. Turn on Developer Mode in Windows: `start ms-settings:developers`.
3. Run `flutter doctor`. The Visual Studio line should have a check mark.

The window has its own data, separate from the phone's. It is in `dev_data\collector.sqlite` in the project folder, and Git ignores it. Start the window from the project folder so it finds that file. To start again with fresh examples, close the window and delete the `dev_data` folder.

## Everyday commands

Run these in PowerShell, in the project folder. For the phone, plug it in with USB debugging on.

| To | Run |
|---|---|
| Run the tests | `flutter test` |
| Run the development version in a Windows window | `flutter run -d windows` |
| Run the development version on the phone | `flutter run -d pixel` |
| Run it without adding example to-dos | `flutter run -d windows --dart-define=SEED=false` |

After changing the database tables, raise `schemaVersion` in `lib/data/app_database.dart`, then run these two. The first saves a snapshot of the new version and writes the upgrade helper. The second regenerates the database code.

```
dart run drift_dev make-migrations
dart run build_runner build
```
