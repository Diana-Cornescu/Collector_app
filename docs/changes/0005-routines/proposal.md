# 0005 Routines

**Status:** approved on 26 December 2026. Built. The manual check has been put off.
**Covers:** phase 5 in [section 9 of the scoping doc](../../scoping.md#9-build-phases).

## Why

Some things need doing again and again, but not on set days, such as laundry. As to-dos they would have to be added again each time. A routine stays in its list and shows how long it has been, so you can see what is getting stale without being nagged.

## What changes

1. **A fourth tab, Routines**, after Inbox, Goals and Projects. The app still opens on the Inbox.
2. **A list of your routines, stalest first.** Each row shows the title and when you last did it, such as "Last done 12 days ago". A box at the bottom adds a routine.
3. **Marking a routine as done.** A button on each row does this. The routine stays in the list, now says "Last done today", and moves to the bottom. "Undo" shows for a few seconds.
4. **Routine details.** Tapping a routine opens it, so you can rename it, correct the day it was last done, archive it or delete it.
5. **An archive for routines**, opened from the Routines page, for ones you no longer do.
6. **Example routines** in Collector Dev, added only when it has no routines at all, archived ones included.

## How it behaves

| Situation                                   | What happens                                                                                                                                            |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| You add a routine                           | Only a title is needed. It says "Not done yet".                                                                                                         |
| You mark a routine as done                  | The current date and time are saved as its "last done". It is never archived by this.                                                                   |
| You undo that                               | It goes back to its earlier "last done", or to "Not done yet", and to its earlier place in the list.                                                    |
| You mark it again on the same day           | It is allowed. Only the latest time is kept.                                                                                                            |
| Midnight passes                             | "Today" becomes "yesterday", because calendar days are counted, not 24-hour periods. As with due dates, the page catches up when you return to the app. |
| A routine has not been done for a long time | It rises to the top. There is no red text, warning or notification.                                                                                     |
| You archive a routine                       | It leaves the list, and "Undo" shows for a few seconds. Putting it back keeps its "last done".                                                          |
| You delete a routine                        | A window names it and asks first.                                                                                                                       |

Blank titles, unsaved changes, failed saves and half-typed text work as they do for the other types.

## Please check these choices

The scoping doc leaves these open. Approving the proposal accepts the "My pick" column.

| Question | My pick | Alternative |
|---|---|---|
| Where do routines you have never done go? | At the top, the first added first, since nothing is staler than never. | At the bottom, until you have done them once. |
| What if you did it yesterday but forgot to mark it? | You can change the "last done" day on the routine's page, to today or any earlier day, or remove it. | Marking it always means now, and the day cannot be changed. |
| What does the button look like? | A round tick button that never stays ticked, because a routine is never finished. | A checkbox like a to-do's, which clears itself after a moment. |

## What is added to the database

- **Routines:** the fields in the data model, except `pinned`, which arrives with pinning in phase 6.

This is database version 6. Your existing to-dos, goals, strategies, projects and subtasks are kept. No package is added.

## Not in this change

- Pinning routines (phase 6) and putting them on the shortlist (phase 7).
- Schedules, repeat intervals, due dates, flags and reminders. The scoping doc leaves these out on purpose.
- A history of every time you did a routine. Only the latest is kept.
- Linking routines to goals or projects.
- Colors, icons and other visual design. This uses Flutter's standard look.

## How you will check it

`manual-check.md` will have the exact commands, using the Windows window. You should be able to:

- add a routine and see "Not done yet";
- see the routines with the stalest at the top;
- mark one as done, see it move to the bottom, and undo it;
- change a routine's "last done" day and see it move to the right place;
- archive a routine, put it back, and find its "last done" unchanged;
- delete a routine after confirming;
- use the Inbox, Goals and Projects as before.

The phase 4 check you put off can still be done at any time. This change does not alter how projects and subtasks work.

## Done when

All of the above is true, the automated tests pass, and you have accepted the change. The specs are then updated and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
