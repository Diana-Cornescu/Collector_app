# Collector

One place to capture everything that needs or wants doing. A personal Android app, built with Flutter and a local SQLite database (Drift), that works fully offline.

Why it exists and what it covers: [docs/scoping.md](docs/scoping.md). How the project is run: [CLAUDE.md](CLAUDE.md).

## Set up on a new computer

1. Install [Flutter](https://docs.flutter.dev/get-started/install) 3.50.4 or newer (`flutter upgrade` updates an older one) and [Android Studio](https://developer.android.com/studio).
2. Run `flutter doctor` and fix anything it reports under "Flutter" or "Android toolchain".
3. In the project folder, run `flutter pub get`.

## Everyday commands

Run these in PowerShell, in the project folder, with the phone plugged in and USB debugging on.

| To | Run |
|---|---|
| Run the tests | `flutter test` |
| Run the development version (Collector Dev) | `flutter run` |
| Run it without adding example to-dos | `flutter run --dart-define=SEED=false` |

After changing the database tables, raise `schemaVersion` in `lib/data/app_database.dart`, then run these two. The first saves a snapshot of the new version and writes the upgrade helper. The second regenerates the database code.

```
dart run drift_dev make-migrations
dart run build_runner build
```
