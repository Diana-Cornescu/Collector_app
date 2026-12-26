# 0006 Pinning

**Status:** approved on 26 December 2026. Built. The manual check has been put off.
**Covers:** phase 6 in [section 9 of the scoping doc](../../scoping.md#9-build-phases).

"Page" below means what opens when you tap Inbox, Goals, Projects or Routines at the bottom of the app.

## Why

As a list grows, the items that matter most to you can end up far down it. Pinning keeps them at the top of their own page, so you see them at a glance without scrolling.

## What changes

1. **Pinned items go to the top of their own page, with a pin icon on the row.** Pinned to-dos are at the top of the Inbox, pinned goals at the top of Goals, pinned projects at the top of Projects, and pinned routines at the top of Routines. There is no separate section or heading, and nothing moves from one page to another.
2. **A pin button** at the top of a to-do's, goal's, project's or routine's own screen. One tap pins it, and another unpins it.
3. **A limit on pins**, 4 on each page to start with.
4. **A Settings screen**, opened with a gear button at the top right of each page. For now it holds one setting, the pin limit, which can be 1 to 10.

For example, with the laundry and the dishes pinned, the Routines page looks like this:

```
Do the laundry                     [pin icon]
Do the dishes                      [pin icon]
Descale the kettle
Back up the photos on the phone
...
```

## How it behaves

| Situation | What happens |
|---|---|
| You pin something | It moves to the top of the same page and shows a pin icon. It is listed once, not twice. |
| You unpin it | The icon goes away, and it returns to its usual place in the list. |
| Nothing on a page is pinned | The page looks as it does now. |
| You mark a pinned routine as done | It stays pinned at the top and says "Last done today". |
| You tick or archive something pinned | It leaves the page, loses its pin and makes room for another. "Undo", which shows for a few seconds, brings it back with its pin. |
| You put something back from an archive | It always comes back unpinned, even if it was pinned before. |
| You try to pin more than the limit | Nothing is pinned. A message says how many pins the page can have, and that you can unpin something or raise the limit in Settings. |
| You lower the limit below the number of pins on any page | Settings refuses, and the limit stays as it was. A message says which page has too many pins, so you can unpin something there first. |
| You pin something while editing it | The pin is saved at once. Your other changes still wait for "Save". |

Deleting something pinned works as it does now, and makes room for another pin. If a pin or the limit cannot be saved, a message says so and nothing changes.

## Please check these choices

Approving the proposal accepts the "My pick" column.

| Question | My pick | Alternative |
|---|---|---|
| Does the limit count each page separately? | Yes, up to 4 on each page, so pinning a routine never uses up room for a project. One setting covers all four pages. | 4 in total across all pages, as the scoping doc says. It was written with a single list of pins in mind. |
| What order are pinned items in? | The order the page already uses, such as stalest first for routines. | The order you pinned them. |
| What happens when you snooze a pinned goal or project? | It moves to the top of the "Snoozed" part of the page and keeps its icon. It returns to the top of the page when you turn snooze off. Until then it still counts toward the limit. | It stays at the top of the page, where it would look active. |

The scoping doc describes pins at the top of one main page. It will be corrected to match this in the last task.

## What is added to the database

- **To-dos, goals, projects and routines:** `pinned`, which starts as no.
- **Settings:** a new table with one row per setting, each with a name and a value. For now it holds the pin limit. The shortlist's setting is added as another row in phase 7.

This is database version 7. Everything you have saved is kept, with nothing pinned. No package is added.

## Not in this change

- Showing pins from different pages together in one place.
- Pinning strategies or subtasks. The scoping doc has pins for the four main types only. On a goal's page, a pinned project shows its icon, but the order there does not change.
- Dragging pins into your own order.
- Pinning from a list without opening the item.
- The shortlist (phase 7).
- Colors, icons and other visual design. This uses Flutter's standard look.

## How you will check it

`manual-check.md` will have the exact commands, using the Windows window. You should be able to:

- pin something on each page and see it at the top of that page with a pin icon, listed once;
- pin four routines, try a fifth, and see the message about the limit;
- raise the limit in Settings, and then pin the fifth;
- try to lower the limit to 4 again, and see Settings refuse until you unpin one;
- tick a pinned to-do, undo it, and find it pinned again;
- mark a pinned routine as done, and see it stay pinned;
- unpin everything, and see each page as it was before;
- close the app, open it again, and find your pins and limit unchanged.

The phase 4 and phase 5 checks you put off can still be done at any time. This change only adds pins and the gear button to those pages.

## Done when

All of the above is true, the automated tests pass, and you have accepted the change. The specs are then updated and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
