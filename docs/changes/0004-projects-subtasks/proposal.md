# 0004 Projects and subtasks

**Status:** approved on 25 December 2026. Built. The manual check has been put off.
**Covers:** phase 4 in [section 9 of the scoping doc](../../scoping.md#9-build-phases).

## Why

Goals hold your long-term aims and the Inbox holds loose to-dos. This phase adds the middle: things you want to finish that take several steps, such as building this app. A project can also be linked to the goal it serves.

## What changes

1. **A third tab, Projects**, after Inbox and Goals. It lists your active projects, with snoozed ones below under a "Snoozed" heading. A box at the bottom adds a project.
2. **A page for each project**, opened by tapping it. It shows the project's end date and goal, if it has them, and lists its subtasks. A box at the bottom adds a subtask, with the same flag and date buttons as the Inbox.
3. **Ticking off subtasks**, with "Undo" for a few seconds, as with to-dos.
4. **Subtask details.** Tapping a subtask opens it, so you can change its title, flags or due date, archive it, or delete it.
5. **Project details.** A pencil on the project's page lets you rename it, set an end date, choose a goal, snooze, archive or delete it.
6. **Linked projects on a goal's page**, under a "Projects" heading below the strategies. Tapping one opens it.
7. **Archives.** The Projects page has its own archive. Ticked and hand-archived subtasks stay on their project's page, under a folded "Archived" heading.
8. **Example projects and subtasks** in Collector Dev, added only when it has no projects at all, archived ones included.
9. **Shared code first.** Subtasks work like to-dos, and projects work much like goals. The parts they have in common are made general before anything new is built, so nothing is written twice. Nothing you see in the Inbox or Goals changes in that step.

## How it behaves

| Situation | What happens |
|---|---|
| You add a project | Only a title is needed. It starts active, with no goal or end date. |
| You add a subtask | Only a title is needed. Flags and a due date are optional. |
| You look at the list of projects | It is alphabetical, ignoring capital letters, like goals. Each row shows how many open subtasks there are, and the end date. |
| A subtask's due date is later than the project's end date | It is allowed, with no warning. |
| You put a ticked subtask back | It is open again, with its flags and date unchanged. |
| You choose a goal for a project | You pick from your active and snoozed goals, or "None". A project has one goal at most. |
| You snooze a project | It moves under "Snoozed". Its subtasks do not change, and you can still open and edit it. |
| You archive a project | It leaves the list with its subtasks, and "Undo" shows for a few seconds. Putting it back brings everything back as it was. |
| You delete a project | A window names it and says how many subtasks go with it, archived ones included. Its goal is not affected. |
| You snooze or archive a goal | Its projects do not change, and they stay linked. |
| You delete a goal | Its strategies are deleted, as now. Its projects stay and no longer have a goal. The window now says so. |

Unsaved changes, failed saves and half-typed text work as they do for goals and strategies.

## Please check these choices

The scoping doc leaves these open. Approving the proposal accepts the "My pick" column.

| Question                                                                             | My pick                                                                                                                                                                                 | Alternative                                                                 |
| ------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| Which page does the app open on, now that projects exist? Phase 3 left this for now. | Still the Inbox, so capture stays fast. Goals and Projects are one tap away.                                                                                                            | Open on Projects.                                                           |
| Where does a ticked subtask go?                                                      | To "Archived" on its project's page, like a ticked to-do or a closed strategy.                                                                                                          | It stays in the list, crossed out, until you archive it.                    |
| What order are subtasks in?                                                          | Two flags, then one, then none. Within each, the order you added them, because steps are usually written first to last.                                                                 | Newest first within each, like to-dos and strategies.                       |
| How do you finish a project?                                                         | You archive it yourself. Nothing happens on its own when the last subtask is ticked, because you may still add more. The archive does not separate finished projects from dropped ones. | Add a "Finished" mark, which also archives the project.                     |
| What does the Projects page show when a date has passed?                             | A passed end date is red, and the row says "Subtask overdue" if an open subtask is past its due date. Neither shows for snoozed projects.                                               | Show only the end date, and see overdue subtasks on the project's own page. |

## What is added to the database

- **Projects and subtasks:** the fields in the data model, except `pinned` on projects, which arrives with pinning in phase 6.

This is database version 5. Your existing to-dos, goals and strategies are kept. No package is added.

## Not in this change

- Routines, pins, the shortlist and notes attached to projects, which have their own phases.
- Moving a subtask to another project, or turning a to-do into a subtask or project.
- Dragging subtasks into your own order.
- Reminders for end dates or due dates. Nothing notifies you.
- Colors, icons and other visual design. This uses Flutter's standard look.

## How you will check it

`manual-check.md` will have the exact commands, using the Windows window. You should be able to:

- add projects and subtasks, and see them in the right order;
- tick a subtask, undo it, tick it again, and put it back from "Archived";
- set an end date and due dates, and see passed ones in red;
- link a project to a goal, and open it from that goal's page;
- snooze a project and make it active again;
- archive a project, put it back, and find its subtasks unchanged;
- delete a project and see the window say what goes with it;
- delete a goal and find its projects still there, without a goal;
- use the Inbox and Goals as before.

## Done when

All of the above is true, the automated tests pass, and you have accepted the change. The specs are then updated and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
