# 0001 Skeleton: manual check

## What changed

Collector now exists as an app that installs on your phone. It opens an empty database and shows one temporary page saying whether that worked. There are two versions: **Collector**, the real one, and **Collector Dev**, for trying things out. You cannot save anything yet; that starts in phase 2.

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

**4. Create your signing key.** Do this once, ever.

```
dart run tool/create_signing_key.dart
```

It prints the folder it made, `.collector-signing` in your user folder. **Copy that whole folder somewhere safe.** It contains the key and its password, so keep it private.

**5. Build and install the real version.**

```
flutter build apk --release
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-release.apk
```

Please do not use `flutter install` for the real version. It removes the old app first, along with everything saved in it.

## Checklist

- [ ] Collector Dev opens and shows "Database ready" and "Version 1".
- [ ] It shows the same after you swipe it away and open it again.
- [ ] Your phone has two separate apps, Collector and Collector Dev.
- [ ] Collector also shows "Database ready" and "Version 1".
- [ ] With airplane mode on, both apps still open and show the same thing.
- [ ] The `.collector-signing` folder is copied somewhere safe.

## Test record

- **Automated tests:** 15 run, 15 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then fixed:** three of the status page tests failed because the tests themselves were set up wrongly (the stand-in database was created outside the test's simulated clock). I fixed that set-up. What they check did not change, and the app code did not change. The database test file also had a wrong import, which I corrected.
- **Test builds:** both versions built on Linux. I inspected the finished apps: the names and app ids differ, backup is on for the real version only, the real version does not ask for internet access, and it is signed with its own key. Building it without a key stops with a clear message.
- **Not tested:** running on a phone or building on Windows. I had neither, so the checklist above is the first time that happens.
