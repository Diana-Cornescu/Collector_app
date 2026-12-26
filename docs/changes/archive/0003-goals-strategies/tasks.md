# 0003 Goals and strategies: tasks

Worked in order, once the proposal is approved. In each task the tests are written before the code. When they pass, the task is ticked and work stops so you can commit it with the message given. Tasks 7 to 11 also save pictures of their screens in this folder.

- [x] **1. Shared saving code.** Move what every type needs out of the to-do model and data access into one place.
  - Tests: the existing to-do tests must still pass, which shows nothing changed.
  - Commit: `draft: share item data access`
- [x] **2. Shared screen parts.** Make the list, add box, edit page, archive page and delete window work for any type.
  - Tests: the existing Inbox, capture, edit and archive tests must still pass.
  - Commit: `draft: share list and add box`
- [x] **3. Goal and strategy models and rules.**
  - Tests: strategy order with mixed statuses, flags and equal times; goals in alphabetical order whatever their capital letters; active and snoozed goals split correctly; check-in yesterday, today and tomorrow; an outcome and notes allowed at every status.
  - Commit: `draft: add goal and strategy models`
- [x] **4. Database version 3.** The two tables, the upgrade and its snapshot. Update the scoping doc and data model diagram to match.
  - Tests: a new database starts at version 3; versions 1 and 2 upgrade to it, and version 2 keeps its to-dos; empty titles, unknown statuses and outcomes, a closed strategy that is not archived, invalid dates and flags, and a strategy without a goal are all refused.
  - Commit: `draft: add goal and strategy tables`
- [x] **5. Data access.** Goals and strategies.
  - Tests: every action, and that the live lists update after it; deleting a goal removes its strategies and leaves other goals alone; archiving and putting back a goal leaves its strategies unchanged; closing archives a strategy, undo restores its earlier status and putting it back makes it "trying"; hand-archiving keeps the status; strategy counts and "Check-in due"; actions on something that no longer exists; everything is still there after reopening.
  - Commit: `draft: add goal and strategy data access`
- [x] **6. Example goals and strategies.** No tests, as this is development tooling.
  - Commit: `draft: add example goals`
- [x] **7. Tabs and Goals page.** The list, the "Snoozed" heading and the add box.
  - Tests: the app opens on the Inbox; switching tabs keeps typed text; loading, error, empty and filled states; "Snoozed" shows only when needed; "Check-in due" shows correctly; adding, blank titles, pressing add twice, and a failed save keeping the text.
  - Commit: `draft: add goals page`
- [x] **8. Goal page.** The strategies and their add box.
  - Tests: empty and filled states; order; status, outcome, flags and check-in date shown correctly; adding, blank titles and a failed save.
  - Commit: `draft: add goal page`
- [x] **9. Strategy page.** Edit, archive and delete.
  - Tests: every field is saved and can be cleared; outcome and notes can be edited at every status; closing moves it to the archive and can be undone; a blank title cannot be saved; leaving with changes asks first; archive can be undone; delete happens only after confirming.
  - Commit: `draft: add strategy editing`
- [x] **10. Goal editing.** Rename, snooze, archive and delete.
  - Tests: snoozing moves the goal and turning it off moves it back; archive can be undone; the delete window gives the right number of strategies, including none and one; delete happens only after confirming.
  - Commit: `draft: add goal editing`
- [x] **11. Archives.** The goal archive page, and the "Archived" heading on a goal's page.
  - Tests: empty and filled states; latest first; put back and delete; "Archived" starts folded up and shows only when needed; an archived strategy can be opened, edited and put back.
  - Commit: `draft: add goal and strategy archives`
- [x] **12. Roll back the Inbox draft.** Remove the saving of half-typed text, with its model, data access and table (database version 4). Update the scoping doc and data model diagram to match.
  - Tests: every earlier version upgrades to version 4 and keeps its to-dos, goals and strategies; the box starts empty after a restart; a failed save still keeps the text, flags and date; adding, and pressing add twice, still work. Tests for the removed feature are deleted.
  - Commit: `rollback: remove inbox draft saving`
- [x] **13. Roll back the JSON code.** Remove the unused JSON conversion from to-dos.
  - Tests: the JSON tests are deleted, and every other to-do test still passes.
  - Commit: `rollback: remove unused json code`
- [x] **14. Finish.** Run the full test suite and code check, bring `README.md` up to date, and write `manual-check.md`. Then stop for your review.
  - Commit: `review: update docs for goals and strategies`

After you accept: update `docs/specs/`, move this folder to `docs/changes/archive/`, and give you the message for the final commit, `complete phase: goals and strategies`.
