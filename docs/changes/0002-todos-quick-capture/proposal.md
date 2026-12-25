# 0002 To-dos and quick capture

**Status:** approved on 25 December 2026. Built, waiting for your manual check.
**Covers:** phase 2 in [section 9 of the scoping doc](../../scoping.md#9-build-phases).

## Why

This is the first version of Collector you can put something into. One-off to-dos are what usually end up on sticky notes, so they come first. The aim is to open the app, tap the box, type, press Enter, and have it saved.

## What changes

1. **The app opens on your inbox**, the list of open to-dos. It replaces the "Database ready" page. If the database cannot open, you still see the error message from phase 1.
2. **Quick capture.** A text box stays at the bottom of the inbox. Enter or the add button saves the to-do, clears the box and leaves the keyboard open for the next one. A flag button and a date button beside it are optional.
3. **Ticking off.** A ticked to-do leaves the inbox and goes to the archive. "Undo" shows for a few seconds.
4. **Editing.** Tapping a to-do opens it, so you can change its title, flags or due date, archive it, or delete it.
5. **An archive page**, opened from the top of the inbox. It lists ticked and hand-archived to-dos, latest first. You can put one back in the inbox or delete it.
6. **A confirmation window** before every delete, naming the to-do. Later phases reuse it.
7. **Example to-dos** in Collector Dev, added only when it has no to-dos at all, archived ones included.

## How it behaves

| Situation | What happens |
|---|---|
| You open the app | You see the full list. The keyboard opens when you tap the box. |
| The box is empty or only has spaces | The add button is off and Enter does nothing. |
| The text is very long | It is saved in full. The inbox shows the first two lines, and opening the to-do shows the rest. |
| You paste several lines | They become one to-do, with the line breaks turned into spaces. |
| You leave or close the app while typing | The text, flags and date are still in the box when you come back. |
| Saving fails | A message says so, and your text stays in the box. |
| You leave the edit page with unsaved changes | A window asks whether to discard them. |
| A due date has passed | The date is shown in red. Nothing moves and nothing notifies you. |
| You put a ticked to-do back | It becomes open again, with its flags and date unchanged. |

## Please check these choices

The scoping doc leaves these open or says two things. Approving the proposal accepts the "My pick" column.

| Question | My pick | Alternative |
|---|---|---|
| What order is the inbox in? | Two flags, then one flag, then none. Newest first within each. | Put the soonest due dates first within each flag level. |
| Can a to-do have extra detail besides its title? | No. Section 1 of the scoping doc mentions "optionally more detail", but the data model has only a title. I followed the data model and will correct that sentence. | Add an optional detail box to the edit page. |

## What is added to the database

- **To-dos:** the fields in the data model, except `pinned`, which arrives with pinning in phase 6.
- **Draft capture:** a single row holding whatever is in the capture box but not yet saved. This is new to the data model, and is what keeps half-typed text safe. The scoping doc and the diagram are updated in the same task.

One package is added: `uuid`, which creates the ids.

## Not in this change

- Goals, projects, routines, notes, pins and the shortlist, which have their own phases.
- Search, reminders and home-screen widgets, which the scoping doc defers.
- Colors, icons and other visual design. This uses Flutter's standard look.

Collector Dev is not backed up, so don't rely on it for real to-dos yet.

## How you will check it

`manual-check.md` will have the exact commands. On your phone you should be able to:

- capture several to-dos in a row without leaving the keyboard once it is open;
- close the app halfway through typing and find the text still there;
- tick, undo, edit, archive, put back and delete to-dos;
- close and reopen the app, in airplane mode too, and find everything as you left it.

## Done when

All of the above is true, the automated tests pass, and you have accepted the change. The specs are then updated and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
