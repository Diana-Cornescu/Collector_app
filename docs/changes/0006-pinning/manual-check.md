# 0006 Pinning: manual check

## What changed

You can pin to-dos, goals, projects and routines. A pinned item stays on its own page, at the top of the list with a pin icon. Each page can have up to 4 pins, and you can change that number on the new Settings page, which opens with the gear button at the top right of each page.

## How to run it

Use PowerShell, in the project folder. You don't need the phone.

**1. Run the tests.** The last line should say "All tests passed!"

```
flutter test
```

**2. Open the app in a Windows window.**

```
flutter run -d windows
```

This updates the database already in `dev_data` and keeps everything in it. Nothing is pinned to start with. The names below are from the examples. If you have changed or deleted those, use any others, or start fresh: close the app, delete the `dev_data` folder and run the command again. That also deletes anything you added in the Windows window. Press `q` in PowerShell to close the app.

## Checklist

**Pinning on each page**

- [ ] The app opens on the Inbox with everything you had before, and no row has a pin icon.
- [ ] Inbox: tap "Buy light bulbs", then the pin button at the top. The button fills in. Go back: it is at the top of the Inbox with a pin icon, and is listed only once.
- [ ] Goals: tap "Read more" and pin it with the button beside the pencil. Go back: it is at the top of Goals with a pin icon.
- [ ] Projects: do the same with "Plan a weekend trip". It is at the top of Projects.
- [ ] Routines: do the same with "Do the laundry". It is at the top of Routines.
- [ ] Unpin "Read more" with the same button. The icon goes away, and it returns to its usual place in the list.

**The limit**

- [ ] Pin three more routines, so that four are pinned. They are at the top, stalest first.
- [ ] Try to pin a fifth. It is not pinned, and a message says "You can pin up to 4 routines. Unpin one, or raise the limit in Settings."
- [ ] You can still pin another to-do. Each page has its own count.
- [ ] Open Settings with the gear button and raise the limit to 5. The fifth routine can now be pinned.
- [ ] Try to lower the limit to 4 again. It stays at 5, and a message says "Routines has more than 4 pins. Unpin some first."
- [ ] Unpin one routine. The limit can now be lowered to 4.
- [ ] The gear button is on all four pages and opens the same Settings page.

**Ticking, archiving and undoing**

- [ ] Tick a pinned to-do. It leaves the Inbox. Tap "Undo": it is back at the top, still pinned.
- [ ] Tick it again and let the message go away. Open the archive and put it back. It returns to the Inbox without a pin.
- [ ] Mark a pinned routine as done. It stays pinned and says "Last done today".
- [ ] Archive a pinned project, then tap "Undo". It comes back pinned.

**Snoozed goals and projects**

- [ ] Pin "Read more", then snooze it with the pencil. It is first under "Snoozed" and keeps its icon.
- [ ] Turn snooze off. It is at the top of the page again.

**The rest of the app**

- [ ] Open a to-do, change its title without saving, and tap the pin button. The new title is still there, waiting for "Save".
- [ ] Pin "Build a garden bed", then open the goal "Grow vegetables". The project shows its pin icon there.
- [ ] Close the app and open it again. Your pins and the limit are as you left them.
- [ ] Unpin everything. Each page looks as it did before.

## Test record

- **Automated tests:** 520 run, 520 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then rewritten:** three of the new tests. Two failed because the stand-in for the database hid a failed save, and one looked for the "Pinned" label in the wrong part of a row. In all three the test was wrong and the app was right.
- **Older tests that were changed:** the ones that name the database version now expect version 7. Others were given the new pin and settings parts so they still run. None were loosened to make them pass.
- **Upgrade:** tests upgrade databases from every earlier version to version 7, and check that everything saved is kept, with nothing pinned.
- **On Windows:** not run by Claude. The checklist above is the first full check there.
