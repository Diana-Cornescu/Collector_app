# 0001 Skeleton: manual check

## What changed

Collector now exists as an app that installs on your phone. It opens an empty database and shows one temporary page saying whether that worked. The version you use for now is called **Collector Dev**. The real one, **Collector**, comes in the release phase. You cannot save anything yet; that starts in phase 2.

## How to run it

Use PowerShell, in the `Collector_app` folder. Plug in your phone with USB debugging on, and accept the prompt on the phone.

**1. Get ready.** This needs Flutter 3.50.4 or newer.

```
flutter --version
flutter upgrade
flutter pub get
```

Skip `flutter upgrade` if your version is new enough.

**2. Run the tests.** The last line should say "All tests passed!"

```
flutter test
```

**3. Install the development version.** The first build can take several minutes.

```
flutter run
```

When the app is open, press `q` in PowerShell to stop. The app stays on your phone.

## Checklist

- [x] Collector Dev opens and shows "Database ready" and "Version 1".
- [x] It shows the same after you swipe it away and open it again.
- [x] With airplane mode on, it still opens and shows the same thing.

## Test record

- **Automated tests:** 15 run, 15 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then fixed:** three of the status page tests failed because the tests themselves were set up wrongly (the stand-in database was created outside the test's simulated clock). I fixed that set-up. What they check did not change, and the app code did not change. The database test file also had a wrong import, which I corrected.
- **Test builds:** both versions build on Linux. I inspected the finished apps: the names and app ids differ, backup is on for the real version only, and the real version does not ask for internet access.
- **On your computer and phone:** Collector Dev was built on Windows and opened on your Pixel 8.
- **Not tested:** backup and restore, which belong to the release phase.
