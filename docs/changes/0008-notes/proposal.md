# 0008 Notes

**Status:** proposed on 26 December 2026. Waiting for your approval.
**Covers:** phase 8 in [section 9 of the scoping doc](../../scoping.md#9-build-phases).

## Why

Everything in the app so far is something to do or to aim for. Some thoughts are neither: an idea that isn't ready to act on, background for a project, or something that inspired you. Notes give those a place, so they don't end up on paper or get forced into a to-do.

## What changes

1. **Notes.** A note is text, as long as you like and with line breaks. It can have a title, but doesn't need one. It has no flags, date or checkbox. It is linked to one goal, linked to one project, or left miscellaneous.
2. **Notes on a goal's or project's page**, under a "Notes" heading below everything that is open there.
3. **An "Add note" button** at the top of a goal's or project's page. The new note is already linked to that goal or project.
4. **A Miscellaneous notes page** for the ones without a link. A notes button at the top of the Inbox opens it, and it has its own "Add note" button. There is no new button at the bottom of the app.
5. **A screen for one note**, for writing a new one and for opening one you have. It has a title box marked as optional, a large text box and a "Linked to" box. An existing note can also be archived or deleted there.
6. **Example notes** in Collector Dev, added only when it has no notes at all, archived ones included.

A project's page looks roughly like this. The first note has a title and the second doesn't:

```
Build a garden bed            [add note] [pin] [pencil]

[ ]  Order the wood                           [2 flags]
[ ]  Measure the space
-------------------------------------------------------
Notes
Where to put it
Raised beds dry out faster, so maybe put it near the
tap. Ask what the neighbors used for...
Edited today

Cedar lasts longer than pine but costs more. The yard
on the main road sells offcuts...
Edited Dec 20
-------------------------------------------------------
Archived                                             v
```

## How it behaves

| Situation | What happens |
|---|---|
| You add a note | You write it and tap "Save". It needs a title, some text or both. In the text, Enter starts a new line. |
| You look at a list of notes | Each row shows the title, if there is one, the first two lines of the text and the day it was last edited. Tapping it opens the whole note. |
| You change what a note is linked to | It moves to that goal's or project's page, or to Miscellaneous notes if you pick "None". You choose from goals and projects that are not archived, snoozed ones included. |
| You leave with unsaved changes | A window asks before discarding them, as on the other edit screens. Unsaved text is lost if the app is closed. |
| You archive a note | It moves under a folded "Archived" heading on the same page, and "Undo" shows for a few seconds. It keeps its link. You can still open and change it, or put it back. |
| You delete a note | A window asks first and names the note by its title, or by how its text starts if it has none. |
| You snooze a goal or project | Its notes do not change. |
| You archive a goal or project | Its notes go out of view with it, unchanged, and come back with it. They do not appear in Miscellaneous notes meanwhile. |
| You delete a goal or project | Its notes stay and become miscellaneous. The window that asks first says how many, archived ones included. |

If a note cannot be saved, a message says so and your text stays on the screen.

## Please check these choices

Approving the proposal accepts the "My pick" column.

| Question | My pick | Alternative |
|---|---|---|
| Where do you open Miscellaneous notes? The scoping doc asks for an area for them, but not a main screen. | A button at the top of the Inbox, because that is where your other loose items are. | A sixth button at the bottom of the app, which is quicker to reach but makes that row crowded. |
| Does that page list every note, or only the ones without a link? | Only the ones without a link. The others are on their goal's or project's page. | Every note, each showing what it is linked to. |
| How do you add a note? | On its own screen, because a note can be long and Enter has to start a new line. | A one-line box at the bottom, as for to-dos. It is quicker, but goals and projects already use that box for strategies and subtasks. |
| What order are notes in? | Last edited first, so what you are working with stays near the top. | Newest first, whatever you edit later. |

## What is added to the database

- **Notes:** a new table with each note's title, if it has one, its text, the goal or project it is linked to, if any, whether it is archived, and when it was created and last edited.

This is database version 9. Everything you have saved is kept. No package is added.

## Not in this change

- Photos in notes, which the scoping doc keeps for a later version.
- Bold text, lists, checkboxes or links you can tap inside a note.
- Linking a note to more than one thing, or to a strategy, subtask, to-do or routine.
- Turning a note into a to-do or project.
- Pinning, snoozing or shortlisting a note.
- Searching notes.
- Colors, icons and other visual design. This uses Flutter's standard look.

## How you will check it

`manual-check.md` will have the exact commands, using the Windows window. You should be able to:

- add a miscellaneous note with a title and several lines, and another without a title, close the app, open it again and find both unchanged;
- add a title to a note that has none, and remove it again;
- add a note from a goal's page and one from a project's page, and see each under "Notes" there and not in Miscellaneous notes;
- edit an older note, and see it move to the top;
- move a note from a goal to a project, and then to "None";
- change a note and leave without saving, and be asked first;
- archive a note, undo it, archive it again, open it under "Archived" and put it back;
- archive a project that has a note, put the project back, and find the note still on it;
- delete a goal that has a note, see the window mention the note, and find it in Miscellaneous notes;
- delete a note;
- use the Inbox, goals and projects as before.

The checks you put off for phases 4 to 7 can still be done at any time. This change adds buttons to the Inbox and to the pages of goals and projects, so those will look slightly different from the earlier pictures.

## Done when

All of the above is true, the automated tests pass, and you have accepted the change. The specs are then updated and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
