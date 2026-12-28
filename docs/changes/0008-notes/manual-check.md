# 0008 Notes: manual check

## What changed

You can now write notes: text that is not something to do, with a title if you want one. A note can belong to a goal or a project, and then shows on its page under "Notes". Notes without a link are in Miscellaneous notes, which opens with a button at the top of the Inbox.

## How to run it

Use PowerShell, in the project folder. You don't need the phone.

**1. Run the tests.** The last line should say "All tests passed!"

```
flutter test
```

**2. Open the app in a Windows window.** If it is already open, press `q` in PowerShell first and start it again, because the database changes in this phase.

```
flutter run -d windows
```

This updates the database already in `dev_data`, keeps everything in it and adds six example notes. The names below are from the examples. If you have changed, archived or deleted "Grow vegetables" or "Build a garden bed", the notes linked to it are not added. To start fresh, close the app, delete the `dev_data` folder and run the command again. That also deletes anything you added in the Windows window.

Go through the checklist from top to bottom, because later checks use what you did before.

## Checklist

**Miscellaneous notes**

- [ ] Everything you had before is still there.
- [ ] Inbox: tap the notes button, the first one at the top right. Miscellaneous notes opens with "Present ideas" and a note about a bakery, and a folded "Archived" heading.
- [ ] Tap "Add note" at the top right. You can type straight away, in the text box. "Save" is off. Write three lines with Enter between them, leave the title empty and save. The note is at the top of the list, and its row shows the first two lines.
- [ ] Tap "Add note" again. Write only a title and save. It is in the list too.
- [ ] Open the bakery note. You see all of its text. Add a title and save. It moves to the top. Open it again, clear the title and save: the row shows only text again.
- [ ] Open "Present ideas", change the text and go back without saving. A window asks first. Tap "Discard": nothing has changed.

**Notes on goals and projects**

- [ ] Goals: open "Grow vegetables". "Notes" is below "Projects", with "What grew last year" and one about swapping seeds. Neither of these is in Miscellaneous notes.
- [ ] Tap "Add note" at the top of that page. "Linked to" already says "Goal: Grow vegetables". Write something and save. It is under "Notes".
- [ ] Projects: open "Build a garden bed". "Where to put it" is under "Notes", below the subtasks. Add a note here too. "Linked to" says "Project: Build a garden bed".

**Moving a note**

- [ ] On the page of "Grow vegetables", open "What grew last year". Change "Linked to" to "Project: Build a garden bed" and save. It leaves this page and is now on the project's page.
- [ ] Open it there, change "Linked to" to "None" and save. It is now in Miscellaneous notes.

**Archiving**

- [ ] On the page of "Build a garden bed", open "Where to put it" and archive it with the button at the top. Tap "Undo": it is back.
- [ ] Archive it again. Open "Archived" at the bottom of the page. It is there with a note icon, among the archived subtasks. Tap it and put it back.
- [ ] Archive the whole project with its pencil. Its notes are not in Miscellaneous notes. Put the project back from the archive of Projects: its notes are still on it.

**Deleting**

- [ ] Add a goal called "Test goal", open it and add two notes. Open its pencil and tap Delete. The window says "Its 2 notes stay, in Miscellaneous notes." Delete the goal: both notes are in Miscellaneous notes.
- [ ] Open one of them and delete it. A window asks first and names the note. After that it is gone.

**The rest**

- [ ] Close the app and open it again. Your notes are as you left them, with their line breaks.
- [ ] In the Inbox, on a goal's page and on a project's page, add something with the box at the bottom, and tick or open it. That works as before.

## Test record

- **Automated tests:** 799 run, 799 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then rewritten:** two of the new tests, both about buttons fitting on a small phone. One measured a title with the test font, which is much wider than the real one. The other looked for a button by the wrong name. In both the test was wrong and the app was right.
- **Older tests that were changed:** the ones that name the database version now expect version 9. Three that check a loading error expect its new wording, which mentions notes. Others were given the new notes part so they still run. None were loosened to make them pass.
- **Upgrade:** tests upgrade databases from every earlier version to version 9, and check that everything saved is kept.
- **Example notes:** no tests, as this is development tooling. Claude tried them once: six are added, a second start adds none, and the linked ones are left out when their goal or project is archived or gone.
- **On Windows:** not run by Claude. The checklist above is the first full check there.
