# 0002 To-dos and quick capture: tasks

Worked in order, once the proposal is approved. In each task the tests are written before the code. When they pass, the task is ticked and work stops so you can commit it with the message given.

- [x] **1. To-do model and rules.** The to-do, the draft, title clean-up, inbox order and the overdue rule.
  - Tests: converting to and from JSON with and without optional fields; titles that are empty, only spaces, very long or several lines; order with mixed flags and equal times; due yesterday, today and tomorrow.
  - Commit: `draft: add to-do model and rules`
- [ ] **2. Database version 2.** The two tables, the upgrade and its snapshot. Update the scoping doc and data model diagram to match.
  - Tests: a new database starts at version 2; a version 1 database upgrades to it; invalid priorities, empty titles, done but not archived, and a second draft row are all refused; the phase 1 database tests still pass.
  - Commit: `draft: add to-do and draft tables`
- [ ] **3. Repositories.** To-dos and the capture draft, with the `uuid` package.
  - Tests: every action, and that the live lists update after it; ticking and putting back; edit times; actions on a to-do that no longer exists; adding clears the draft; a failed add keeps the draft and saves nothing; everything is still there after closing and reopening.
  - Commit: `draft: add to-do repositories`
- [ ] **4. Example to-dos.**
  - Tests: added to an empty table; not added when any to-do exists, including an archived one; not added when turned off or in the real version.
  - Commit: `draft: add example to-dos`
- [ ] **5. Inbox.** The start-up check and the list, with ticking and undo.
  - Tests: loading, error, empty and filled states; flags, dates and overdue shown correctly; long titles cut to two lines; tick and undo; 1,000 to-dos.
  - Commit: `draft: add inbox`
- [ ] **6. Quick capture.** The bar at the bottom of the inbox.
  - Tests: the keyboard stays closed until the box is tapped; Enter and the add button both save; the box clears and keeps the keyboard; blank text does nothing; pressing add twice quickly saves once; flags and date are saved, then reset; the draft returns after a restart; a failed save keeps the text and shows a message.
  - Commit: `draft: add quick capture`
- [ ] **7. Edit page and confirmation window.** Edit, archive and delete.
  - Tests: changes are saved; a due date can be removed; a blank title cannot be saved; leaving with changes asks first, and leaving without them does not; delete happens only after confirming.
  - Commit: `draft: add to-do editing`
- [ ] **8. Archive page.** The list, putting back and deleting.
  - Tests: empty and filled states; latest first; ticked and hand-archived to-dos look different; put back returns it to the inbox; delete happens only after confirming.
  - Commit: `draft: add archive`
- [ ] **9. Finish.** Run the full test suite and code check, build the development version, bring `README.md` up to date, and write `manual-check.md`. Then stop for your review.
  - Commit: `draft: add manual check for to-dos`

After you accept: update `docs/specs/`, move this folder to `docs/changes/archive/`, and give you the message for the final commit.
