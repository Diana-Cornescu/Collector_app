# 0005 Routines: design

This follows the earlier designs, mainly [0003](../archive/0003-goals-strategies/design.md) and [0004](../0004-projects-subtasks/design.md). Only what is new is described here.

## Shared code

The shared item model, data access base, list, list page, add box, edit page and archive page are used as they are. The one change is to the date picker and its field: they can be given a latest day, so "last done" cannot be in the future. Due dates, end dates and check-in dates do not use it.

A routine is an `Item`, not a `Task`. A task is archived when ticked and has flags and a due date, and none of that is true of a routine.

## Database: version 6

**`routines`**

| Column | Stored as | Rules |
|---|---|---|
| `id` | text | random UUID, primary key |
| `title` | text | not empty |
| `last_done` | UTC time as ISO text | empty until first done |
| `archived` | yes/no | starts as no |
| `created_at`, `last_edited_at` | UTC time as ISO text | set by the data access layer |

The upgrade from version 5 only creates this table. Existing tables are not touched. A snapshot of version 6 is saved.

## Rules in `domain/`

- **Order:** never done first, the first added at the top. Then by `last_done`, earliest first. The full time is compared, so of two routines done today, the later one is lower.
- **Days since last done:** the number of calendar days from the day of `last_done`, in the phone's time zone, to today. A time in the future, which can only happen if the phone's clock is changed, counts as today.

## Data access

- A live list of open routines and one of archived routines.
- Add, edit, archive, put back and delete.
- **Mark as done** saves the current time as `last_done`.
- **Restore** sets `last_done` to a given earlier value, or empties it. "Undo" uses this.

All of these update `last_edited_at`, as for the other types. The list order does not use it.

## Screens

- **Row:** the round button on the left, the title, and "Not done yet", "Last done today", "Last done yesterday" or "Last done 12 days ago" below it.
- **Edit page:** the title and a "Last done" day, which can be removed. A picked day is saved as noon on that day, or as the current time if it is today. If the day is not changed, the exact time is kept.
- **Archive:** works like the to-do archive. Routines can be put back or deleted, but not opened.

## Example data

Seven routines: never done, done today, yesterday, 5, 12 and 40 days ago, and one archived. One has a long title. They follow the same rules as the other examples, including `--dart-define=SEED=false`, and are checked separately, so they also appear in a Collector Dev that already has other examples.

## Tests

As before, data access tests run against real SQLite and screen tests use stand-in data access. The example data has no tests, because it is development tooling (Rule 2).
