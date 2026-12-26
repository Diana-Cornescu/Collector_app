# 0003 Goals and strategies

**Status:** done. Accepted on 25 December 2026.
**Covers:** phase 3 in [section 9 of the scoping doc](../../../scoping.md#9-build-phases).

## Why

To-dos cover the loose, one-off things. This phase gives your long-term aims a place, together with a record of what you have tried for each one and whether it worked.

## What changes

1. **Two tabs at the bottom of the app:** Inbox and Goals. The app still opens on the Inbox.
2. **A Goals page.** It lists your active goals, with snoozed ones below under a "Snoozed" heading. A box at the bottom adds a goal.
3. **A page for each goal**, opened by tapping it. It lists the goal's strategies, and a box at the bottom adds one.
4. **Strategy details.** Tapping a strategy opens it, so you can change its title, status (not tried, trying or closed), outcome (worked, didn't work or mixed), notes, flags and check-in date. The outcome and notes are optional and can be filled in at any status. You can also archive or delete it.
5. **Closing a strategy.** "Closed" means you tried it and are finished with it. It moves to the archive by itself.
6. **Goal details.** An edit button on the goal's page lets you rename, snooze, archive or delete the goal.
7. **Archives.** The Goals page has its own archive for goals. Closed and hand-archived strategies stay on their goal's page, under an "Archived" heading that is folded up until you tap it.
8. **Example goals and strategies** in Collector Dev, added only when it has no goals at all, archived ones included.
9. **The Inbox box no longer saves half-typed text**, so every add box works the same way. This is rolled back at the end of the phase.
10. **One shared version of the common code.** Phase 2 wrote saving, archiving, deleting, lists and the add box for to-dos only. They are made general first, so goals, strategies and later types use the same code. Nothing you see in the Inbox changes.

## How it behaves

| Situation                                                    | What happens                                                                                                                   |
| ------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------ |
| You add a goal or strategy                                   | Only a title is needed. A new goal is active. A new strategy is "not tried", with no outcome, flags or date.                   |
| You leave a page or close the app while typing in an add box | Text you have not added may be lost. This includes the Inbox box, which kept its text until now.                               |
| You look at the list of goals                                | It is alphabetical, ignoring capital letters. The "Snoozed" part is too.                                                       |
| You look at a goal's strategies                              | Trying comes first, then not tried. Within each, two flags come first, then one, then none, and then the newest.               |
| You close a strategy                                         | It moves to "Archived" with its outcome and notes, and "Undo" shows for a few seconds. An outcome is not required.             |
| You archive a strategy by hand                               | It keeps its status, so an idea you never tried stays "not tried".                                                             |
| You snooze a goal                                            | It moves under "Snoozed". Its strategies do not change, and you can still open and edit it.                                    |
| You archive a goal                                           | It leaves the list with its strategies, and "Undo" shows for a few seconds. Putting it back brings everything back as it was.  |
| You delete a goal                                            | A window names the goal and says how many strategies go with it, archived ones included. Nothing is deleted until you confirm. |
| You delete a strategy                                        | A window names it and asks first.                                                                                              |
| You leave a details page with unsaved changes                | A window asks whether to discard them, as with to-dos.                                                                         |
| Saving fails                                                 | A message says so, and what you typed stays.                                                                                   |

## Please check these choices

The scoping doc leaves these open. The "My pick" column was accepted with the proposal.

| Question                                                     | My pick                                                                                                                                                                                                                                 | Alternative                                |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------ |
| Which page does the app open on?                             | Inbox, so capture stays fast. The scoping doc makes browsing goals and projects the main view, so we look at this again in phase 4, when projects exist.                                                                                | Open on Goals now.                         |
| What happens when a check-in date arrives?                   | The date is highlighted, but not in red because it is not a deadline. The goal's row on the Goals page also says "Check-in due", unless the goal is snoozed. It stays until you change or remove the date, or the strategy is archived. | Show the date only on the goal's own page. |
| What status does a closed strategy get when you put it back? | "Trying", since you are picking it up again.                                                                                                                                                                                            | "Not tried".                               |

## What is added to the database

- **Goals and strategies:** the fields in the data model, except `pinned` on goals, which arrives with pinning in phase 6.
- **Strategy status** has three values: not tried, trying and closed. The scoping doc and the diagram now say tried or not tried, so they are corrected in the same task.

- **Draft capture**, the table that held half-typed Inbox text, is removed. The scoping doc and the diagram are updated in the same task.

Your existing to-dos are kept. No package is added.

The to-do code that converts to and from JSON is also rolled back at the end, and goals and strategies do not get any. JSON is the text format a future backend would use, and nothing in the app uses it today. The later export is SQL and does not need it either. It can be added once, for every type, if a backend is built.

## Not in this change

- Projects, and linking them to goals (phase 4).
- Pins, the shortlist and notes attached to goals, which have their own phases.
- Reminders for check-in dates. Nothing notifies you.
- A dated history for each strategy, which the scoping doc keeps for later.
- Colors, icons and other visual design. This uses Flutter's standard look.

## How you will check it

`manual-check.md` will have the exact commands, using the Windows window. You should be able to:

- add goals and strategies, and see them in the right order;
- write an outcome and notes on a strategy at any status;
- close a strategy, see it move to "Archived", and put it back;
- set a check-in date for today and see it highlighted;
- snooze a goal and make it active again;
- archive a goal, put it back, and find its strategies unchanged;
- delete a goal and see the window say what goes with it;
- close the app halfway through typing in the Inbox box, and find the box empty and your to-dos still there.

## Done when

All of the above is true, the automated tests pass, and you have accepted the change. The specs are then updated and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
