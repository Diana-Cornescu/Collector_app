# 0005 Routines: tasks

Worked in order, once the proposal is approved. In each task the tests are written before the code. When they pass, the task is ticked and work stops so you can commit it with the message given. Tasks 5 and 6 also save pictures of their screens in this folder.

- [x] **1. Routine model and rules.**
  - Tests: never done comes first, the first added at the top; then the stalest; two done on the same day; equal times keep a steady order; days counted across midnight, a month, a year and a clock change; a time in the future counts as today.
  - Commit: `draft: add routine model`
- [x] **2. Database version 6.** The table, the upgrade and its snapshot.
  - Tests: a new database starts at version 6; every earlier version upgrades to it and keeps everything in it; an empty title is refused; a new routine has no "last done".
  - Commit: `draft: add routine table`
- [x] **3. Data access.**
  - Tests: every action, and that the live lists update after it; marking as done never archives; marking twice keeps the latest time; undo restores the earlier time, or none; archiving and putting back keep "last done"; blank titles; actions on a routine that no longer exists; everything is still there after reopening.
  - Commit: `draft: add routine data access`
- [x] **4. Example routines.** No tests, as this is development tooling.
  - Commit: `draft: add example routines`
- [x] **5. Routines page.** The fourth tab, the list, the add box, marking as done and undo.
  - Tests: the app still opens on the Inbox; switching tabs keeps typed text; loading, error, empty and filled states; the wording for never, today, yesterday and longer ago; the date catches up when the app returns to the screen; adding, blank titles and a failed save keeping the text; marking as done moves the routine down, and undo moves it back; a failed mark leaves it as it was.
  - Commit: `draft: add routines page`
- [x] **6. Routine editing and archive.** Rename, change "last done", archive, put back and delete, and the archive page.
  - Tests: the title and day are saved; the day can be removed; a future day cannot be picked; saving only a new title keeps the exact time; other date pickers still allow future days; a blank title cannot be saved; leaving with changes asks first; archive can be undone; put back and delete from the archive; delete happens only after confirming.
  - Commit: `draft: add routine editing and archive`
- [x] **7. Finish.** Run the full test suite and code check, bring the scoping doc, the diagram and `README.md` up to date, and write `manual-check.md`. Then stop for your review.
  - Commit: `review: update docs for routines`

The specs were updated on 26 December 2026, ahead of the manual check, because you put the check off.

After you accept: correct `docs/specs/` if the check changed anything, move this folder to `docs/changes/archive/`, and give you the message for the final commit, `complete phase: routines`.
