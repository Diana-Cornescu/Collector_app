# 0004 Projects and subtasks: tasks

Worked in order, once the proposal is approved. In each task the tests are written before the code. When they pass, the task is ticked and work stops so you can commit it with the message given. Tasks 7 to 11 also save pictures of their screens in this folder.

- [x] **1. Share the to-do code.** Make the done mark, due date, row, add box and edit fields work for subtasks too.
  - Tests: the existing to-do tests must still pass, which shows nothing changed.
  - Commit: `draft: share to-do code`
- [x] **2. Share the goal code.** Make the order, snooze switch and delete wording work for projects too.
  - Tests: the existing goal tests must still pass.
  - Commit: `draft: share goal code`
- [x] **3. Project and subtask models and rules.**
  - Tests: subtask order with mixed flags and equal times; projects in alphabetical order, with snoozed ones apart; end dates and due dates yesterday, today and tomorrow; "Subtask overdue" for active and snoozed projects.
  - Commit: `draft: add project and subtask models`
- [x] **4. Database version 5.** The two tables, the upgrade and its snapshot.
  - Tests: a new database starts at version 5; every earlier version upgrades to it and keeps its to-dos, goals and strategies; empty titles, invalid dates and flags, a done subtask that is not archived, a subtask without a project, and a project linked to a goal that does not exist are all refused.
  - Commit: `draft: add project and subtask tables`
- [x] **5. Data access.** Projects and subtasks, and the project count on goals.
  - Tests: every action, and that the live lists update after it; deleting a project removes its subtasks and leaves other projects and its goal alone; deleting a goal keeps its projects, without a goal; snoozing or archiving a goal leaves its projects linked; archiving and putting back a project leaves its subtasks unchanged; ticking, undoing and hand-archiving a subtask; counts and "Subtask overdue"; actions on something that no longer exists; everything is still there after reopening.
  - Commit: `draft: add project and subtask data access`
- [x] **6. Example projects and subtasks.** No tests, as this is development tooling.
  - Commit: `draft: add example projects`
- [x] **7. Projects page.** The third tab, the list, the "Snoozed" heading and the add box.
  - Tests: the app still opens on the Inbox; switching tabs keeps typed text; loading, error, empty and filled states; subtask count, end date and "Subtask overdue" shown correctly; adding, blank titles and a failed save keeping the text.
  - Commit: `draft: add projects page`
- [x] **8. Project page.** The subtasks, their add box, ticking and undo, and the "Archived" heading.
  - Tests: empty and filled states; order; flags and due dates shown correctly; adding with and without flags and a date; tick and undo; "Archived" starts folded up and shows only when needed; unticking puts a subtask back; a failed save.
  - Commit: `draft: add project page`
- [x] **9. Subtask editing.** Edit, archive, put back and delete.
  - Tests: every field is saved and can be cleared; a blank title cannot be saved; leaving with changes asks first; archive can be undone; an archived subtask can be edited and put back; delete happens only after confirming.
  - Commit: `draft: add subtask editing`
- [x] **10. Project editing and archive.** Rename, end date, goal, snooze, archive and delete, and the project archive page.
  - Tests: the end date and goal can be set and removed; the goal picker lists active and snoozed goals, and keeps a linked goal that is archived; snoozing moves the project and turning it off moves it back; archive can be undone; put back and delete from the archive; the delete window gives the right number of subtasks, including none and one; delete happens only after confirming.
  - Commit: `draft: add project editing and archive`
- [x] **11. Projects on a goal's page.** The "Projects" heading, and the new line in the goal's delete window.
  - Tests: only that goal's open projects are listed; the heading shows only when needed; a project opens from there, and archiving it there can be undone; a goal with projects but no strategies; the delete window says that projects stay, for none, one and several.
  - Commit: `draft: show projects on goal page`
- [x] **12. Finish.** Run the full test suite and code check, bring the scoping doc, the diagram and `README.md` up to date, and write `manual-check.md`. Then stop for your review.
  - Commit: `review: update docs for projects and subtasks`

The specs were updated on 25 December 2026, ahead of the manual check, at your request.

After you accept: correct `docs/specs/` if the check changed anything, move this folder to `docs/changes/archive/`, and give you the message for the final commit, `complete phase: projects and subtasks`.
