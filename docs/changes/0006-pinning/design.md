# 0006 Pinning: design

This follows the earlier designs, mainly [0004](../0004-projects-subtasks/design.md) and [0005](../0005-routines/design.md). Only what is new is described here.

## Database: version 7

**`todos`, `goals`, `projects` and `routines`** each get one column:

| Column | Stored as | Rules |
|---|---|---|
| `pinned` | yes/no | starts as no |

**`settings`** is new and has one row per setting:

| Column | Stored as | Rules |
|---|---|---|
| `name` | text | primary key, so each setting is there once |
| `value` | text | not empty |

This phase uses one row:

| `name` | `value` |
|---|---|
| `max_pins` | `4` |

A new setting is a new row, so later settings need no change to the table. Values are text so that any kind of setting fits. The app turns `max_pins` into a number and checks it.

A setting that was never changed has no row, and its default applies: 4 for `max_pins`. The default and the highest limit, 10, are each written in one place in `domain/`.

The upgrade from version 6 adds the four columns and creates the table. Existing rows are kept, unpinned. A snapshot of version 7 is saved.

## Rules in `domain/`

- **What counts:** pinned items of the same type that are not archived. Each type has its own count, and all use the same limit.
- **Pinning** is refused when that count has reached the limit. Unpinning always works.
- **Lowering the limit** is refused while any type has more pins than the new limit. So no type can ever have more pins than the limit.
- **Archiving and ticking** clear `pinned`, so an archived item is never pinned and always comes back from the archive unpinned.
- **"Undo"** right after archiving or ticking puts the item back and pins it again if it was pinned. If the room was taken in those few seconds, it comes back unpinned.
- **Order:** pinned items first, then the rest. Both keep the order the page already uses. For goals and projects this applies to the active ones and to the snoozed ones separately, so a pinned snoozed goal is first under "Snoozed".

## Data access

- **Items:** the four types share the code for pinning, unpinning, archiving and undoing. The count, the limit and the change are handled in one transaction, so the limit cannot be passed by accident. A refusal is its own kind of error, so the screen can explain it instead of saying that the save failed.
- **Settings:** a live value of the pin limit, and a way to change it. A limit outside 1 to 10 is refused, and so is one below the number of pins of any type. That check and the change are in one transaction, and the refusal says which types have too many.

Pinning updates `last_edited_at`, like every other change. No open list is sorted by it.

## Screens

- **Pin button:** on the edit page of a to-do or routine, and on a goal's or project's own page, beside the pencil. It is filled in when the item is pinned.
- **Rows:** a pinned item has a small pin icon at the right end of its row, after any flags or text such as "Subtask overdue". Screen readers say "Pinned". The lists get no new headings. A project on a goal's page uses the same row, so it shows the icon too, but the order there does not change.
- **Settings page:** opened with a gear button beside the archive button on all four pages. It has the limit, with a minus and a plus button that save at once. They are off at 1 and 10.

## Example data

Nothing is pinned in the examples, so they cannot use up your pins. You pin them yourself in the manual check.

## Tests

As before, data access tests run against real SQLite and screen tests use stand-in data access.
