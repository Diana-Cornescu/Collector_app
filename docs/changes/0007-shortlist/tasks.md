# 0007 Shortlist: tasks

Worked in order, once the proposal is approved. In each task the tests are written before the code. When they pass, the task is ticked and work stops so you can commit it with the commands given. Tasks 4 to 6 also save pictures of their screens in this folder.

- [x] **1. Database version 8.** The shortlist table, the upgrade and its snapshot.
  - Tests: a new database starts at version 8; every earlier version upgrades to it and keeps everything in it, with an empty shortlist; a second row for the same item, an unknown type, including a goal or project, and 0 or 31 days are refused.
  - Commit: `draft: add shortlist to database`
- [x] **2. Decay rules and setting.**
  - Tests: days left and how full the circle is on the first day, the last day and the day after, for an item on the setting and for ones with more and fewer days; less decay, more decay and no difference, also after the setting changes; an item's own days win over the setting; a change of time zone, and a clock moved back; the order, fewest days left first, including ties; the setting is 3 until changed, accepts 1 and 30, refuses 0 and 31, and is still there after reopening; a saved value that is not valid counts as the default; the pin limit works as before.
  - Commit: `draft: add decay rules and setting`
- [x] **3. Shortlist data access.**
  - Tests: adding and taking off each type; adding twice lists it once and leaves its count as it was; ticking, closing, archiving and marking as done take it off, and undoing each brings it back with the right days; putting an item back from the archive, or unticking it there, never returns it to the shortlist, even with days left; archiving or snoozing a goal or project leaves its strategies or subtasks on the shortlist with the same days left, and others in it can still be added; adding an archived item is refused; changing an item leaves its count as it was; resetting decay works once, is refused the second time and changes nothing then, is still used up after an undo, and works again once the item is added anew; changing the setting; clean-up keeps what is still listed; deleting an item, or a goal or project with its children, leaves no rows behind; actions on something that no longer exists.
  - Commit: `draft: add shortlist data access`
- [x] **4. Star button.** On the edit pages of to-dos, strategies, subtasks and routines.
  - Tests: it shows whether the item is on the shortlist; it adds and takes off; unsaved changes on the page are kept; it is not shown on archived items, goals or projects; it works when the goal or project is snoozed or archived; a failed save leaves it as it was; the top of each page fits at phone width.
  - Commit: `draft: add shortlist button`
- [x] **5. Shortlist page.** The fifth button at the bottom, and the list.
  - Tests: the app opens on the Shortlist page, also when it is empty; each type's row shows the right details and opens the right screen; ticking, which closes a strategy, and marking as done work there, with undo; the order; the circle is as full as it should be, and screen readers get the days left; days are worked out again when the app returns to the screen; empty, loading and error states; long titles; all five buttons fit at phone width.
  - Commit: `draft: add shortlist page`
- [x] **6. Days for one item, and the decay setting.** The small window, the days left in the circle, the message on the edit page and the new line in Settings.
  - Tests: tapping the circle opens the window; it shows "1 day left" or "2 days left", the item's days and whether they are the default; the number in the circle, also with very large text; the message on the edit page for less and more decay, and none when there is no difference or the item is not on the shortlist; plus and minus save, and are off at 30 and 1; "Use the default", "Reset decay", which is off once used, and "Take off the shortlist"; the setting saves and the list follows it; items with their own days do not; lowering and raising it again brings items back; failed saves.
  - Commit: `draft: add decay controls`
- [x] **7. Finish.** Run the full test suite and code check, bring the scoping doc (the shortlist is part of Collector, it holds no whole goals or projects, the app opens on it, the decay setting starts at 3 days instead of 5, and decay counts from when an item was added, with one reset, instead of from when you last used it), the diagram (the shortlist table has `reset_at` instead of `last_interaction`, no `id` of its own, and the setting starts at 3) and `README.md` up to date, and write `manual-check.md`. Then stop for your review.
  - Commit: `review: update docs for shortlist`

The specs were updated on 26 December 2026, ahead of the manual check, because you put the check off.

After you accept: correct `docs/specs/` if the check changed anything, move this folder to `docs/changes/archive/`, and give you the commands for the final commit, `complete phase: shortlist`.
