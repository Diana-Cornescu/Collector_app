# 0003 Goals and strategies: design

This follows the [0001](../archive/0001-skeleton/design.md) and [0002](../archive/0002-todos-quick-capture/design.md) designs. Only what is new is described here.

## Shared code

Phase 2 code that is the same for every type is moved into one place and used by to-dos, goals and strategies. Later types use it too.

| Shared part | What it covers |
|---|---|
| Item model | the fields every item has: id, title, archived, created and edited times |
| Data access base | new ids and times, title check, updating the edit time, archive, delete, and the error for an item that no longer exists |
| Screens | the live list with its loading, error and empty states; the add box; the edit page; the archive page; the delete window; flags and the date button |

Each type still lists its own fields, because they differ, and adds only its own rules, such as closing a strategy.

The middleman between the screens and the database stays: screens only ever talk to the data access layer.

The JSON conversion on to-dos is rolled back at the end of the phase, along with its tests. Only tests use it, and goals and strategies never get any. This replaces the JSON part of the 0001 conventions. Models stay plain and separate from the database, so it can be added later.

## Database: versions 3 and 4

Version 3 adds the two tables below. Version 4, in the rollback task, removes `draft_capture`.

**`goals`**

| Column | Stored as | Rules |
|---|---|---|
| `id` | text | random UUID, primary key |
| `title` | text | not empty |
| `snooze` | yes/no | starts as no, which means active |
| `archived` | yes/no | starts as no |
| `created_at`, `last_edited_at` | UTC time as ISO text | set by the data access layer |

**`strategies`**

| Column | Stored as | Rules |
|---|---|---|
| `id` | text | random UUID, primary key |
| `goal_id` | text | must be an existing goal; deleting the goal deletes the strategy |
| `title` | text | not empty |
| `status` | text | `not_tried`, `trying` or `closed`; starts as `not_tried`; a closed strategy must also be archived |
| `outcome` | text | optional at any status; `worked`, `did_not_work` or `mixed` |
| `outcome_detail` | text | optional at any status; shown as "Notes" |
| `priority` | number | 0, 1 or 2; starts at 0 |
| `check_in_date` | text, `YYYY-MM-DD` | optional; must be a real date |
| `archived` | yes/no | starts as no |
| `created_at`, `last_edited_at` | UTC time as ISO text | set by the data access layer |

As in version 2, the database enforces these rules itself. The upgrade from version 2 only creates the two tables and an index on `goal_id`, so to-dos are not touched. The upgrade to version 4 only drops `draft_capture`. A snapshot of each version is saved. They are separate versions because Collector Dev will already be on version 3 when the rollback is built.

## Rules in `domain/`

- **Titles** use the same clean-up as to-dos. Notes keep their line breaks, and blank ones are saved as empty.
- **Strategy order:** trying, then not tried; most flags first within each; then the most recently added. Archived strategies are sorted by `last_edited_at`, latest first.
- **Goal order:** alphabetical, ignoring capital letters, split into active and snoozed.
- **Closing** sets `status` to closed and `archived` to yes together. Putting a closed strategy back sets it to trying. One archived by hand keeps its status throughout.
- **Check-in due:** the date is today or earlier. This differs from a due date, which is overdue only from the next day. It is worked out again when the app returns to the screen.
- **A goal shows "Check-in due"** when it is active and has a strategy with a check-in due that is not archived.

## Data access

- **Goals:** live lists of open goals (each with its strategy count and whether a check-in is due) and archived goals; add, rename, snooze, archive, put back and delete.
- **Strategies:** a live list for one goal, archived ones included; add, edit, archive, put back and delete. "Undo" after closing restores the earlier status, unlike putting back later.

Editing a strategy does not change its goal's `last_edited_at`. Archiving a goal does not change its strategies.

## Screens

- The tabs are Flutter's standard bottom navigation bar. Both pages stay loaded, so switching keeps your place.
- The add box for goals and strategies takes a title only. Flags and dates are set on the strategy's page. Text not added yet is not saved.
- An archived strategy can be opened, and everything except its status can be edited. Its page has "put back" in place of "archive".
- The goal archive works like the to-do archive: put back or delete, but not open.
- Everything under "Shared code" is reused, with wording that fits each type.

## Rolling back the Inbox draft

The draft model, its data access, its table and their tests are removed, and the capture bar keeps its text, flags and date only while it is on screen. A failed save still keeps them in the box. Adding a to-do becomes a plain insert.

## Example data

Five goals: one with several strategies, one with a check-in due, one with no strategies, one snoozed and one archived. Together the strategies cover each status, outcome and flag level, check-in dates past, today and later, a long title, one closed strategy and one archived by hand.

They follow the same rules as the example to-dos, including `--dart-define=SEED=false`. Goals are checked separately from to-dos, so they also appear in a Collector Dev that already has to-dos.

## Tests

Data access tests run against real SQLite, and screen tests use stand-in data access. The example data has no tests, because it is development tooling (Rule 2).
