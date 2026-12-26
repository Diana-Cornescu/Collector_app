# 0007 Shortlist: design

This follows the earlier designs, mainly [0006](../0006-pinning/design.md). Only what is new is described here.

## Database: version 8

**`shortlist`** is new and has one row per shortlisted item:

| Column | Stored as | Rules |
|---|---|---|
| `item_type` | text | `todo`, `strategy`, `subtask` or `routine`; primary key together with `item_id` |
| `item_id` | text | the item's id |
| `decay_override` | whole number | optional; 1 to 30 |
| `added_at` | date and time | in UTC |
| `reset_at` | date and time | in UTC; blank until "Reset decay" is used |

This differs from the diagram in two ways. The table has no `id` of its own, because the type and item id already identify the row and keep an item from being listed twice. And `reset_at` replaces `last_interaction`, because using an item no longer affects its count.

**`settings`** gets a row named `default_decay_days` once the setting is changed. Until then the default, 3, applies. The default and the range are each written in one place in `domain/`.

The upgrade from version 7 creates the table and changes nothing else. A snapshot of version 8 is saved.

## Rules in `domain/`

- **Days left** = the item's own number of days, or else the setting, minus the calendar days since `reset_at`, or since `added_at` if that is blank, in the phone's time zone. If the clock was moved back, the count is never more than the full number.
- **The circle** is filled by days left divided by the item's full number of days: its own if it has one, or else the setting. So a 7-day item with 4 days left is four sevenths full, whatever the setting is.
- **Less or more decay:** the item's own number of days compared with the current setting. More days is less decay, fewer days is more decay, and the same number is no difference. Changing the setting can change the answer.
- **An item is on the shortlist** when it has a row and all of these are true:
  - it has at least 1 day left;
  - it is not archived;
  - if it is a routine, it has not been done since `added_at`.
- **This is worked out, not saved.** Archiving and marking as done leave the row alone, so "Undo" brings the item back with the right count.
- **Putting back from the archive** deletes the row, in the same transaction, so the item does not return to the shortlist. "Undo" uses the same code to take the item out of the archive, so it says that it is an undo and keeps the row.
- **Goals and projects have no effect.** Archiving or snoozing one leaves its strategies or subtasks on the shortlist, and others in it can still be added.
- **Order:** fewest days left first, then the count that started earliest, then id.

## Resetting decay

"Reset decay" sets `reset_at`, and is refused when that is already set, so it works once for each row. Nothing else moves the count: changes to the item do not touch the `shortlist` table. Adding the item again after it has left makes a new row, so it can be used once more. Adding an item that is still on the shortlist changes nothing.

## Data access

- **Shortlist:** a live list of shortlisted items with their days left; whether one item is on it; add, take off, reset decay, and set or clear an item's own days. Adding replaces an old row of an item that has left, so it starts fresh. Adding an archived item is refused. The star button is not shown there, so this is only a safeguard.
- **Items** are loaded with the queries each type already has, limited to the ids on the shortlist.
- **Settings:** a live value of the decay setting, and a way to change it. The code that reads the pin limit is made to work for any whole-number setting.
- **Clean-up:** rows with no days left, and rows whose item is gone, are deleted when the app starts and when it returns to the screen. Until then they are only hidden, which is why raising the setting again brings items back. Without this, raising it months later would bring back old items. Deleting an item also deletes its row, and deleting a goal or project deletes those of its strategies or subtasks.

`item_id` can point to four tables, so the database cannot check it as a foreign key. A row whose item is gone is never shown.

## Screens

- **Opening the app:** the Shortlist page is the one selected at start. Coming back to the app while it is still running keeps the page you were on, as now.
- **Star button:** on the edit pages of the four types, beside the pin button on to-dos and routines. Strategies and subtasks have no pin. The pages of goals and projects do not change. It is filled in when the item is on the shortlist, and is not shown on archived items. It saves at once and keeps unsaved changes on the page, like the pin button. Edit pages for to-dos and routines then have four buttons at the top, so the page title is checked at phone width.
- **Shortlist page:** rows of all four types. Each has the checkbox or "Mark as done" button its type already has. A strategy has a checkbox only here, and ticking it closes the strategy with its other fields as they are. Below the title are the type, its goal or project, and its date. At the end are its flags and then the circle, which opens the small window when tapped. There is no box for adding. When it is empty, a message says how to add something.
- **Circle:** drawn with Flutter's own progress circle, so no package is needed. The number of days left is inside it, and shrinks to fit if the phone's text size is large. Less or more decay is not marked on it. Screen readers say the days left and "Less decay" or "More decay".
- **Message on the edit page:** at the top, while the item is on the shortlist and has less or more decay.
- **Small window:** the days left in words, minus and plus for the days, "Use the default", "Reset decay" and "Take off the shortlist". Once the reset is used, its button is off and says so.
- **Settings page:** the decay setting, below the pin limit and with the same minus and plus buttons.
- **A new day:** days left are worked out again when the app returns to the screen, like the dates on the other pages.

## Tests

As before, data access tests run against real SQLite and screen tests use stand-in data access. The clock is passed in, so no test waits for a day to pass.
