# 0002 To-dos and quick capture: manual check

## What changed

Collector now opens on your inbox. You can add to-dos from the box at the bottom, tick them off, edit them, archive them and delete them. Everything stays on your phone and works offline. Collector Dev starts with a few example to-dos.

## How to run it

Use PowerShell, in the `Collector_app` folder, with your phone plugged in and USB debugging on.

**1. Get the packages.** This phase added one, `uuid`.

```
flutter pub get
```

**2. Run the tests.** The last line should say "All tests passed!"

```
flutter test
```

**3. Install and open the app.** This updates the Collector Dev already on your phone.

```
flutter run
```

When the app is open, press `q` in PowerShell to stop. The app stays on your phone.

The examples are added only when there are no to-dos at all, archived ones included. To stop them being added, use `flutter run --dart-define=SEED=false`.

## Checklist

**Adding**

- [ ] The app opens on "Inbox" with the keyboard closed. Tapping the box at the bottom opens it.
- [ ] Type a to-do and press Enter. It appears in the list, the box clears and the keyboard stays open, so you can add another straight away.
- [ ] Add one with a flag and a due date. Both show in the list, and the box goes back to no flags and no date.
- [ ] With the box empty, the add button is gray and Enter does nothing.
- [ ] Type half a to-do, swipe the app away and open it again. The text is still in the box.

**The list**

- [ ] Two-flag to-dos are first, then one flag, then none. In each group the newest is on top.
- [ ] A due date that has passed is red. Today's is not.

**Ticking, editing and archiving**

- [ ] Tick a to-do. It leaves the inbox, and "Undo" brings it back.
- [ ] Tap a to-do, change its title, flags and date, and save. The inbox shows the changes.
- [ ] Change something and go back without saving. The app asks before discarding it.
- [ ] Open a to-do and press the archive button at the top. It leaves the inbox, and "Undo" brings it back.
- [ ] Open a to-do and press delete. A window names the to-do. "Cancel" keeps it, and "Delete" removes it.

**The archive** (the icon at the top right of the inbox)

- [ ] It shows what you ticked and what you archived by hand, with different icons, latest first.
- [ ] Put one back. It is in the inbox again, with its flags and date.
- [ ] Delete one. The app asks first.

**Keeping your data**

- [ ] Close the app, turn on airplane mode and open it again. Everything is as you left it.

## Test record

- **Automated tests:** 132 run, 132 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then fixed in the app:**
  - With the keyboard open, the list shrank to about one row. I saw this in a test picture, wrote a test that failed because of it, and fixed the app.
  - Coming back from the edit page opened the keyboard again. A test caught it, and I fixed the app.
- **Tests that were changed:** none were loosened to make them pass. The phase 1 tests now expect database version 2, and the "Database ready" page tests now check that the inbox opens instead. One test file was damaged by the rename to "draft capture" and was repaired.
- **Upgrade:** a test upgrades a version 1 database, like the one phase 1 left on your phone, to version 2.
- **Test build:** Collector Dev builds on Linux.
- **Not tested here:** anything on a real phone. The checklist covers that, especially the real keyboard and swiping the app away.
