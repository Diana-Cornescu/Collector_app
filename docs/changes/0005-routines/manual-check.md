# 0005 Routines: manual check

## What changed

Collector has a fourth tab, Routines, for things you do again and again without a schedule. The list shows how long ago you last did each one, stalest first. Marking a routine as done keeps it in the list and moves it to the bottom. Routines can be renamed, archived, put back and deleted, and you can correct the day one was last done.

## How to run it

Use PowerShell. You don't need the phone.

**1. Go to the project folder and run the tests.** The last line should say "All tests passed!"

```
cd C:\Users\Personal\Documents\projects\Collector_app
flutter test
```

**2. Open the app in a Windows window.**

```
flutter run -d windows
```

This updates the database already in `dev_data` and keeps everything in it. Example routines are added only when there are no routines at all, archived ones included. To get all the examples fresh, close the app and delete the `dev_data` folder first. That also deletes anything you added in the Windows window. Press `q` in PowerShell to close the app.

The examples get their dates on the day they are added, so the numbers of days below are higher if you first opened this version on an earlier day.

## Checklist

**Routines page**

- [ ] The app opens on the Inbox, and your to-dos, goals and projects are still there. The Routines tab shows the routines.
- [ ] "Descale the kettle" is at the top and says "Not done yet". Below it, the stalest comes first: "Back up the photos on the phone" (40 days ago), then the bathroom (12), the laundry (5), the recycling (yesterday) and the dishes (today).
- [ ] Nothing is red, however long ago it was done.
- [ ] Add a routine in the box at the bottom. It says "Not done yet" and sits below "Descale the kettle", and the box clears.

**Marking as done** (the round button on each row)

- [ ] Mark the laundry as done. It moves to the bottom and says "Last done today".
- [ ] Tap "Undo". It goes back to its earlier place and number of days.
- [ ] Mark "Descale the kettle" as done, then undo it. It says "Not done yet" again.
- [ ] Mark the dishes as done, although they were already done today. They stay in the list and still say "Last done today".

**Editing a routine** (tap it)

- [ ] Rename a routine and save. The list shows the new title, and the number of days is unchanged.
- [ ] Change the "Last done" day to yesterday and save. The routine says "Last done yesterday" and moves to the matching place.
- [ ] Open the date picker again. Days after today cannot be picked.
- [ ] Remove the day with the x and save. The routine says "Not done yet" and moves to the top part of the list.
- [ ] Change something and go back without saving. The app asks before discarding it.
- [ ] Delete a routine with the button at the top. A window names it and asks first. "Cancel" keeps it, and "Delete" removes it.

**Archive**

- [ ] Archive a routine with the button at the top of its page. It leaves the list, and "Undo" brings it back.
- [ ] Archive it again, then open the archive with the button at the top right of the Routines page. It is there, with "Stretch before bed".
- [ ] Put it back. Its "last done" is unchanged.
- [ ] Delete "Stretch before bed" from the archive. A window asks first.

**The rest of the app**

- [ ] The Inbox, Goals and Projects work as before.
- [ ] Due dates, end dates and check-in dates can still be set to a day in the future.
- [ ] Close the app and open it again. Everything is as you left it.

## Test record

- **Automated tests:** 412 run, 412 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then rewritten:** one. An older test expected database version 5, and failed when this phase raised it to 6. It now expects version 6.
- **Other older tests that were changed:** two more places that name the database version. The upgrade test now also covers projects and subtasks, and the tabs test covers the new tab. None were loosened to make them pass.
- **Upgrade:** tests upgrade databases from every earlier version to version 6, and check that to-dos, goals, strategies, projects and subtasks are kept.
- **On Windows:** not run by Claude. The checklist above is the first full check there.
