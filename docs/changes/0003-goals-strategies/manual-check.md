# 0003 Goals and strategies: manual check

## What changed

Collector now has two tabs, Inbox and Goals. You can add goals, add strategies to each goal, and record how each strategy went. Goals can be snoozed, and both goals and strategies can be archived, put back and deleted. The Inbox box no longer saves half-typed text when the app closes.

## How to run it

Use PowerShell, in the `Collector_app` folder. You don't need the phone.

**1. Run the tests.** The last line should say "All tests passed!"

```
flutter test
```

**2. Open the app in a Windows window.**

```
flutter run -d windows
```

This updates the database already in `dev_data` and keeps your to-dos. Example goals are added only when there are no goals at all, archived ones included. Press `q` in PowerShell to close the app.

## Checklist

**Goals page**

- [ ] The app opens on the Inbox, and your to-dos are still there. The Goals tab shows the goals.
- [ ] Goals are in alphabetical order, with snoozed ones under "Snoozed".
- [ ] Add a goal in the box at the bottom. It appears in its alphabetical place, and the box clears.
- [ ] "Eat better" says "Check-in due". The snoozed guitar goal does not, although its check-in date has passed.

**A goal and its strategies**

- [ ] Tap "Get a new job". Strategies you are trying come first, then not tried. In each group, more flags come first, then the newest.
- [ ] Add a strategy. It shows as "Not tried", with no flags or date.
- [ ] Open it, give it an outcome, notes, a flag and a check-in date of today, and save while it is still "Not tried". The list shows the outcome, flag and date, and the date is purple.
- [ ] Change something and go back without saving. The app asks before discarding it.

**Closing and archiving a strategy**

- [ ] Open a strategy, choose "Closed" and save. It leaves the list, and "Undo" brings it back with its earlier status.
- [ ] Close it again, then tap "Archived" at the bottom of the list. It is there, with its outcome.
- [ ] Open it from there. You can change everything except the status. Press "Put back" at the top, and it returns to the list as "Trying".
- [ ] Archive a "Not tried" strategy with the button at the top. Under "Archived" it still says "Not tried".
- [ ] Delete a strategy. A window names it and asks first.

**Editing a goal** (the pencil at the top right of its page)

- [ ] Rename a goal. The new name shows on its page and in the list.
- [ ] Turn on "Snooze" and save. The goal moves under "Snoozed". Turn it off, and it moves back.
- [ ] Archive a goal that has strategies. It leaves the list, and "Undo" brings it back.
- [ ] Archive it again, then open the goal archive with the button at the top right of the Goals page. Put the goal back, and its strategies are unchanged.
- [ ] Delete "Get a new job". The window says how many strategies go with it, archived ones included. "Cancel" keeps it, and "Delete" removes it.

**The Inbox**

- [ ] Adding, ticking, editing and archiving to-dos works as before.
- [ ] Type half a to-do, close the app and open it again. The box is empty, and your to-dos and goals are still there.

## Test record

- **Automated tests:** 222 run, 222 pass. The code check (`flutter analyze`) finds no problems.
- **Fixed in the app along the way:** renaming and closing a strategy in the same save showed the old title in the message. It now shows the new one, and a test covers it.
- **Failed first, then rewritten:** three tests still expected database version 3 after the Inbox rollback, and now expect version 4.
- **Tests that were changed:** two older tests look for the new kind of list that has headings. Tests that used the removed draft or JSON code were rewritten without it. None were loosened to make them pass.
- **Tests that were deleted:** those for saving half-typed text and for JSON, because both features are gone.
- **Upgrade:** tests upgrade databases from every earlier version to version 4, and check that to-dos, goals and strategies are kept.
- **On Windows:** not run by Claude. This checklist is the first check there.
