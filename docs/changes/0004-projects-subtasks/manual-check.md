# 0004 Projects and subtasks: manual check

## What changed

Collector has a third tab, Projects. Each project has its own page with subtasks, which work like to-dos. A project can have an end date and can be linked to a goal, and the goal's page then lists it. Projects can be snoozed, archived, put back and deleted.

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

This updates the database already in `dev_data` and keeps your to-dos, goals and strategies. Example projects are added only when there are no projects at all, archived ones included. To get all the examples fresh, close the app and delete the `dev_data` folder first. That also deletes anything you added in the Windows window. Press `q` in PowerShell to close the app.

The examples get their dates on the day they are added, so a date below may look different if you first opened this version on an earlier day.

## Checklist

**Projects page**

- [ ] The app opens on the Inbox, and your to-dos and goals are still there. The Projects tab shows the projects.
- [ ] Projects are in alphabetical order, with "Digitize old photos" under "Snoozed".
- [ ] "Paint the hallway" shows its end date in red and says "Subtask overdue". "Digitize old photos" does neither, although its dates have passed.
- [ ] Add a project in the box at the bottom. It appears in its alphabetical place, and the box clears.

**A project and its subtasks**

- [ ] Tap "Build a garden bed". Two flags come first, then one, then none.
- [ ] Add two subtasks with only a title. They go to the bottom, in the order you added them.
- [ ] Add one with a flag and a due date. Both show in the list, and the box clears.
- [ ] Tick a subtask. It leaves the list, and "Undo" brings it back.
- [ ] Tick it again, then tap "Archived" at the bottom of the list. It is there, with a ticked checkbox.
- [ ] Untick it there. It returns to the list, with its flags and date unchanged.

**Editing a subtask** (tap it)

- [ ] Change its title, flags and due date, and save. The list shows the changes.
- [ ] Give one a due date before today. The date is red.
- [ ] Change something and go back without saving. The app asks before discarding it.
- [ ] Archive one with the button at the top. Under "Archived" it has an archive icon instead of a checkbox. Open it there and put it back.
- [ ] Delete a subtask. A window names it and asks first.

**Editing a project** (the pencil at the top right of its page)

- [ ] Rename a project and set an end date. Both show on its page and in the list.
- [ ] Choose a goal. The list has "None" first, then your goals in alphabetical order. The goal shows on the project's page.
- [ ] Turn on "Snooze" and save. The project moves under "Snoozed". Turn it off, and it moves back.
- [ ] Archive a project that has subtasks. It leaves the list, and "Undo" brings it back.
- [ ] Archive it again, then open the project archive with the button at the top right of the Projects page. Put it back, and its subtasks are unchanged.
- [ ] Delete a project that has subtasks. The window says how many go with it, archived ones included. "Cancel" keeps it, and "Delete" removes it.

**Projects and goals**

- [ ] Link a project to a goal, then open that goal. The project is under "Projects", below the strategies.
- [ ] Tap it there. Its page opens, and going back returns to the goal.
- [ ] Archive the goal. The project is still in the list, and its page marks the goal "(archived)". Put the goal back.
- [ ] Delete the goal. The window says that the project stays. Afterwards the project is still in the list, without a goal.

**The rest of the app**

- [ ] The Inbox works as before: adding, ticking, editing and archiving to-dos.
- [ ] Goals work as before: adding and editing goals and strategies.
- [ ] Close the app and open it again. Everything is as you left it.

## Test record

- **Automated tests:** 340 run, 340 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then rewritten:** none. No test had to be changed because the app failed it.
- **Older tests that were changed:** the ones that name the database version now expect version 5. One expects the new message for when a goal's page cannot load, which now mentions projects. The rest were only given the new parts they need to run, or an extra check. None were loosened to make them pass.
- **Upgrade:** tests upgrade databases from every earlier version to version 5, and check that to-dos, goals and strategies are kept.
- **On Windows:** not run yet. The checklist above is the first check there.
