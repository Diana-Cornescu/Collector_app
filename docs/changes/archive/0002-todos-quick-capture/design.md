# 0002 To-dos and quick capture: design

This follows the layout and the "Conventions for later phases" in the [0001 design](../0001-skeleton/design.md). Only what is new is described here.

## Files

```
lib/
├── main.dart        connects the parts and adds the example data
├── domain/          to-do model, draft capture, inbox order, data access interfaces
├── data/            the two tables, the data access classes, example data
└── ui/              start-up check, inbox, capture bar, edit page, archive page,
                     confirmation window
```

The phase 1 status page becomes the start-up check. It shows the progress circle, then either the inbox or the existing error message. "Database ready" is no longer shown.

## Database: version 2

**`todos`**

| Column | Stored as | Rules |
|---|---|---|
| `id` | text | random UUID, primary key |
| `title` | text | not empty |
| `done` | yes/no | starts as no; a done to-do must also be archived |
| `due_date` | text, `YYYY-MM-DD` | optional; must be a real date |
| `priority` | number | 0, 1 or 2; starts at 0 |
| `archived` | yes/no | starts as no |
| `created_at`, `last_edited_at` | UTC time as ISO text | set by the data access layer, to the millisecond |

The database enforces these rules itself, so a bug in a screen cannot save an invalid to-do.

**`draft_capture`** has `title`, `priority` and `due_date`, and can hold only one row.

The upgrade from version 1 creates both tables. A version 2 snapshot is saved, and a test upgrades a version 1 database to it. Drift's setting for storing times as text is turned on in `build.yaml`. No table exists yet, so there is nothing to convert.

## Rules in `domain/`

- **Title clean-up:** line breaks become spaces, and spaces at both ends are removed. An empty result is not saved.
- **Inbox order:** priority from high to low, then newest first.
- **Overdue:** the due date is before today in the phone's time zone. A to-do due today is not overdue. This is worked out again when the app returns to the screen, so it stays right after midnight.

## Data access

This is the layer between the screens and the database. The 0001 design calls it the repository layer.

**To-dos:** live lists of the inbox and the archive; add, edit, tick, archive, put back and delete.

- Ticking sets `done` and `archived` together. Putting back clears both.
- Every change updates `last_edited_at`. The archive is sorted by it, latest first.
- Undo is the same action as putting back.

**Draft capture:** read, save and clear. The draft is saved as you type. Adding a to-do and clearing the draft happen in one transaction, so closing the app at that moment can neither lose the to-do nor add it twice.

The current time and new ids are passed in, so tests can control them.

## Screens

- Screens receive their data access from `main.dart`. Flutter's own state handling is enough, so no state-management package is added.
- The lists build only the rows on screen, so they stay fast as they grow.
- Dates use Flutter's standard date picker and date formatting.
- The confirmation window is one shared function that takes the title, the text and the button label.

## Example data

About ten to-dos that cover each case: every flag level, overdue, due today, due later, no date, a very long title, one ticked and one archived by hand. Due dates are set relative to the day they are added.

They are added after the database opens, only in the development version and only when `todos` is empty. If you delete every to-do, archived ones included, the examples come back at the next start. `--dart-define=SEED=false` stops them being added, but does not remove ones already there.

## Package

| Package | Version | Used for |
|---|---|---|
| `uuid` | 4.7.0 | creating ids |

This was the latest version on pub.dev on 25 December 2026.

## Tests

Data access tests run against real SQLite. Screen tests use stand-in data access with no database.
