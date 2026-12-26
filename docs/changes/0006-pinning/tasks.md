# 0006 Pinning: tasks

Worked in order, once the proposal is approved. In each task the tests are written before the code. When they pass, the task is ticked and work stops so you can commit it with the commands given. Tasks 4 to 6 also save pictures of their screens in this folder.

- [x] **1. Database version 7.** The `pinned` columns, the settings table, the upgrade and its snapshot.
  - Tests: a new database starts at version 7; every earlier version upgrades to it and keeps everything in it, with nothing pinned; a second row for the same setting and an empty value are refused.
  - Commit: `draft: add pins and settings to database`
- [x] **2. Settings data access.**
  - Tests: the limit is 4 until changed; a change is saved, updates the live value and is still there after reopening; 1 and 10 are accepted; 0 and 11 are refused; a saved value that is not a valid limit counts as the default.
  - Commit: `draft: add settings data access`
- [x] **3. Pinning rules and data access.**
  - Tests: pinning and unpinning each type; each type has its own count, with the same limit; pinning at the limit is refused and changes nothing; pinning something already pinned is allowed; ticking and archiving clear the pin and make room; putting back from the archive never pins; undoing brings the pin back, unless the room was taken; lowering the limit is refused while any type has more pins than that, changes nothing and says which; it works once enough are unpinned, and archived items do not get in the way; editing and marking a routine as done keep the pin; deleting makes room; the order of pins; actions on something that no longer exists.
  - Commit: `draft: add pinning data access`
- [x] **4. Settings page.** The gear button on each of the four pages, and the pin limit.
  - Tests: it opens from all four pages; the current limit is shown; plus and minus save it; they are off at 10 and 1; the message when pins prevent a lower limit names the right page; loading and error states; a failed save leaves the limit as it was.
  - Commit: `draft: add settings page`
- [x] **5. Pin button.** On the pages of all four types.
  - Tests: it shows whether the item is pinned; it pins and unpins; unsaved changes on the page are kept; the message at the limit gives the right number; a failed save leaves the pin as it was; strategies and subtasks have no pin button.
  - Commit: `draft: add pin button`
- [x] **6. Pinned items at the top.** The order and the pin icon on Inbox, Goals, Projects and Routines.
  - Tests, for each page: pinned items are at the top, in the page's own order, listed once, with the icon; other items have no icon; the icon shows together with flags, "Check-in due" and "Subtask overdue"; unpinning puts an item back in its usual place; a pinned item that is snoozed is first under "Snoozed"; ticking, marking as done and undo work on pinned rows; a goal's page keeps its projects in the same order as before; typed text in the box is kept when pins change.
  - Commit: `draft: show pinned items first`
- [x] **7. Finish.** Run the full test suite and code check, bring the scoping doc (pins are at the top of each page, not one main page), the diagram (settings has one row per setting) and `README.md` up to date, and write `manual-check.md`. Then stop for your review.
  - Commit: `review: update docs for pinning`

The specs were updated on 26 December 2026, ahead of the manual check, because you put the check off.

After you accept: correct `docs/specs/` if the check changed anything, move this folder to `docs/changes/archive/`, and give you the commands for the final commit, `complete phase: pinning`.
