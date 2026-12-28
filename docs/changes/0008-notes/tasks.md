# 0008 Notes: tasks

Worked in order, once the proposal is approved. In each task the tests are written before the code. When they pass, the task is ticked and work stops so you can commit it with the commands given. Tasks 4 to 6 also save pictures of their screens in this folder.

- [x] **1. Shared code.** The parts of the items and edit page that notes will share are made general. Nothing you see changes.
  - Tests: every existing test still passes, and the database still matches its version 8 snapshot; the edit page can make the title optional, and still requires it for every existing type; an item without a title goes by another name in messages and in the delete window.
  - Commit: `draft: share item code with notes`
- [x] **2. Database version 9.** The notes table, the upgrade and its snapshot.
  - Tests: a new database starts at version 9; every earlier version upgrades to it and keeps everything in it, with no notes; a blank title, a note with neither title nor text, both a goal and a project, and a goal or project that does not exist are refused; deleting a goal or project leaves its notes without a link.
  - Commit: `draft: add notes to database`
- [x] **3. Notes data access.**
  - Tests: the text is cleaned at both ends and keeps its line breaks; a title only, text only and both are accepted, and a note with neither is refused; a blank title counts as none; very long text; the name is the title or, without one, the first line that is not blank; adding with a goal, a project and no link; each list holds only its own notes, split into open and archived, last edited first, including ties; editing the title, text and link; adding and removing a title; a note of an archived goal or project keeps its link and is not miscellaneous; a deleted goal's or project's notes become miscellaneous, archived ones stay archived, and their edit time does not change; the number of notes on a goal and a project; archive, put back and delete; actions on something that no longer exists.
  - Commit: `draft: add notes data access`
- [x] **4. Note screen and Miscellaneous notes.** The button on the Inbox, the page and the screen for one note.
  - Tests: the button opens the page; empty, loading and error states; rows show the title if there is one, two lines of text and the day; adding with and without a title; Enter starts a new line in the text and moves on from the title; "Save" is off when title and text are both blank or nothing has changed; leaving with and without changes; the "Linked to" box lists the right goals and projects in order, keeps an archived one, and says so when they cannot be loaded; archive with undo, put back, and delete with its window; opening an archived note; failed saves keep the title and text; the top of the Inbox fits at phone width.
  - Commit: `draft: add miscellaneous notes`
- [ ] **5. Notes on goals and projects.** The "Add note" button, the "Notes" heading, archived notes and the delete window.
  - Tests: a new note is linked to the page it was added from; "Notes" shows only when there are open ones, and in the right place; archived notes are under "Archived" with the others; changing the link takes a note off the page; the delete windows say how many notes stay, for none, one and several; strategies, subtasks and projects on those pages work as before; the top of both pages fits at phone width with a long title.
  - Commit: `draft: add notes to goals and projects`
- [ ] **6. Example notes.**
  - Tests: added only to the development version, only when there are no notes at all, and not when examples are turned off; linked ones are left out when their goal or project is missing or archived; running it twice adds nothing.
  - Commit: `draft: add example notes`
- [ ] **7. Finish.** Run the full test suite and code check, bring the scoping doc and the diagram up to date (a note has an optional title, and an optional `goal_id` and `project_id` instead of `linked_type` and `linked_id`, and Miscellaneous notes opens from the Inbox), check `README.md`, and write `manual-check.md`. Then stop for your review.
  - Commit: `review: update docs for notes`

After you accept: update `docs/specs/`, move this folder to `docs/changes/archive/`, and give you the commands for the final commit, `complete phase: notes`.
