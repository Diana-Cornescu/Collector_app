# 0004 Projects and subtasks: design

This follows the earlier designs, mainly [0003](../archive/0003-goals-strategies/design.md). Only what is new is described here.

## Shared code

The shared item model, data access base, list, add box, edit page and archive page from phase 3 are used as they are. Two more groups of code are made general first:

| Now only for | Shared part | Also used by |
|---|---|---|
| To-dos | the done mark, due date and overdue rule; ticking and putting back; the row with its checkbox; the box with flag and date buttons; the edit page's fields | subtasks |
| Goals | alphabetical order with snoozed ones apart; the snooze switch; the wording that says what else is deleted | projects |

To-dos and subtasks keep separate tables and separate data access, because a subtask belongs to a project. Each lists its own fields and adds only its own rules.

## Database: version 5

**`projects`**

| Column | Stored as | Rules |
|---|---|---|
| `id` | text | random UUID, primary key |
| `goal_id` | text | optional; must be an existing goal; deleting the goal empties it |
| `title` | text | not empty |
| `end_date` | text, `YYYY-MM-DD` | optional; must be a real date |
| `snooze` | yes/no | starts as no, which means active |
| `archived` | yes/no | starts as no |
| `created_at`, `last_edited_at` | UTC time as ISO text | set by the data access layer |

**`subtasks`**

| Column | Stored as | Rules |
|---|---|---|
| `id` | text | random UUID, primary key |
| `project_id` | text | must be an existing project; deleting the project deletes the subtask |
| `title` | text | not empty |
| `done` | yes/no | starts as no; a done subtask must also be archived |
| `due_date` | text, `YYYY-MM-DD` | optional; must be a real date |
| `priority` | number | 0, 1 or 2; starts at 0 |
| `archived` | yes/no | starts as no |
| `created_at`, `last_edited_at` | UTC time as ISO text | set by the data access layer |

As before, the database enforces these rules itself. The upgrade from version 4 only creates the two tables, with an index on `goal_id` and one on `project_id`. Existing tables are not touched. A snapshot of version 5 is saved.

## Rules in `domain/`

- **Subtask order:** most flags first, then the first added. Archived subtasks are sorted by `last_edited_at`, latest first.
- **Project order:** the same rule as goals.
- **Ticking** sets `done` and `archived` together. Putting back clears both. A subtask archived by hand is not marked as done.
- **Passed dates:** an end date or due date is overdue from the next day, as with to-dos.
- **A project shows "Subtask overdue"** when it is active and has an overdue subtask that is not archived.

## Data access

- **Projects:** live lists of open projects, archived projects and one goal's open projects, each project with its goal's title, its subtask counts and its earliest open due date; one live project; add, edit, archive, put back and delete.
- **Subtasks:** a live list for one project, archived ones included; add, edit, tick, archive, put back and delete.
- **Goals:** each goal also gets its number of linked projects, archived ones included, for the delete window.

Changing a subtask does not change its project's `last_edited_at`. Archiving a project does not change its subtasks. Archiving, snoozing or deleting a goal does not change its projects, except that deleting it empties their `goal_id`.

## Screens

- **Project page:** the end date and goal are shown above the subtasks. The goal is text only, so opening a project from a goal and then the goal again cannot pile up pages.
- **Archived subtasks** can be opened and edited like archived strategies, with "put back" in place of "archive". A done one shows a ticked checkbox, and unticking it also puts it back. A hand-archived one shows the archive icon.
- **Goal picker:** open goals in alphabetical order, snoozed ones included, with "None" first. If the linked goal is archived, it stays selected and is marked "(archived)" here and on the project's page.
- **Goal page:** the "Projects" heading sits between the strategies and "Archived", and shows only when the goal has open projects. The shared list learns to show two kinds of item. The box there still adds strategies only.
- **Project archive:** works like the goal archive. Projects can be put back or deleted, but not opened.

## Example data

Five projects: one linked to an example goal, with several subtasks; one with a passed end date and an overdue subtask; one with no subtasks; one snoozed; and one archived. Together the subtasks cover each flag level, due dates past, today and later, a long title, one done and one archived by hand.

They follow the same rules as the other examples, including `--dart-define=SEED=false`. Projects are checked separately, so they also appear in a Collector Dev that already has goals. The linked one uses the example goal "Grow vegetables", and stands alone if that goal is gone.

## Tests

As before, data access tests run against real SQLite and screen tests use stand-in data access. The example data has no tests, because it is development tooling (Rule 2).
