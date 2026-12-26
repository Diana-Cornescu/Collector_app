# 0007 Shortlist

**Status:** approved on 26 December 2026. In progress.
**Covers:** phase 7 in [section 9 of the scoping doc](../../scoping.md#9-build-phases).

"Decay" below is the scoping doc's word for this: an item drops off the shortlist by itself after a number of days.

## Why

The other pages hold everything you might do. The shortlist holds only what you are working on now, from all of them, in one place. Because items drop off after a few days, it stays short without any tidying.

## What changes

1. **A Shortlist page**, as a fifth button at the bottom of the app, after Routines. The app now opens on this page instead of the Inbox.
2. **A star button** at the top of the edit screen of a to-do, strategy, subtask or routine. One tap puts it on the shortlist, and another takes it off. A whole goal or project cannot be shortlisted, only the strategies and subtasks in it, because those are what you can act on.
3. **Decay.** An item stays for 3 days after you add it, then drops off. Nothing else about it changes, and it is still on its own page. You can reset its decay once, which gives it its full days again.
4. **A circle on each row that shows the time left.** It is full at the start and empties a little each day. The row has no day count in words.
5. **A decay setting** in Settings, from 1 to 30 days, which starts at 3.
6. **A different number of days for one item**, if you want it. Tapping its circle opens a small window that says how many days are left. There you can change its days, reset its decay or take it off. The circle then shows how it differs from the setting:
   - **more days, so less decay:** a plus and an up arrow inside the circle;
   - **fewer days, so more decay:** a minus and a down arrow inside the circle.

The page looks roughly like this:

```
[done]  Do the laundry                               (half circle, + and up arrow)
        Routine, last done 5 days ago
[ ]     Order the wood                    [2 flags]  (full circle)
        Subtask of Build a garden bed, due Jan 2
```

You can tick a to-do or subtask, or mark a routine as done, right there. Ticking a strategy closes it, and you can add an outcome later. Tapping a row opens that item's own screen.

## How it behaves

| Situation | What happens |
|---|---|
| You shortlist something | It appears on the Shortlist page and also stays on its own page. |
| You tap "Reset decay" | It gets its full number of days again. This works once, and then the button is off. |
| You open it or change it | Its count goes on as before. |
| You shortlist something again after it dropped off or you took it off | It starts fresh, with its full days and one reset. |
| A day passes | The circle empties by one day's share of that item's own number of days, not of the setting. An item with 3 days loses a third each day. One with 7 days loses a seventh, so after 3 days it is still more than half full. The day after its last day, the item is gone from the page. |
| You open an item that has its own number of days | A message on its screen says how it differs, such as "Less decay: stays 10 days instead of 3" or "More decay: stays 2 days instead of 3". |
| An item's own number is the same as the setting | It looks like any other item, with no sign in the circle and no message. |
| You tick a to-do or subtask, close a strategy, or archive any item | It is archived as it is now, so it leaves the shortlist. |
| You mark a routine as done | It leaves the shortlist and stays on the Routines page. |
| You tap "Undo", which shows for a few seconds after any of these | The item returns to the shortlist as it was, with the same days left. |
| You put something back from the archive | It does not return to the shortlist, even if it was there before. You can shortlist it again. |
| You archive or snooze a goal or project | Its strategies or subtasks stay on the shortlist until their own days run out. You can still add others from it. |
| You change the decay setting | It applies at once to every item without its own number of days. Items already past the new number leave. If you raise it again before you leave the app, they come back. |
| You delete something | It leaves the shortlist for good. Deleting a goal or project does the same to its strategies or subtasks. |

If a change cannot be saved, a message says so and nothing changes.

## Please check these choices

Approving the proposal accepts the "My pick" column.

| Question | My pick | Alternative |
|---|---|---|
| Does the shortlist belong in Collector? The scoping doc leaves this open, because it is close to planning. | Yes. It only shows what you chose, with no dates or times to do things. | Leave it for a separate planning app, and go on to notes (phase 8). |
| What order is the shortlist in? | Fewest days left first. Items rise as their days run out, so the ones about to drop off are at the top. This goes by days, not by how full the circle is. | Two flags first, then one, then none. Routines have no flags, so they would always be last. |
| Does a routine leave when you mark it as done? | Yes. The scoping doc says it "slides back afterward". | It stays until its days run out. |
| Is there a limit on how many items it holds? | No. Decay keeps it short. | A limit in Settings, like the one for pins. |

## What is added to the database

- **Shortlist:** a new table with one row per shortlisted item: which item it is, when it was added, when you reset its decay if you did, and its own number of days if you gave it one.
- **Settings:** one more row, for the decay setting.

This is database version 8. Everything you have saved is kept, and the shortlist starts empty. No package is added.

## Not in this change

- Shortlisting a whole goal or project.
- Reminders or notifications, including before something drops off.
- Adding a new item straight from the Shortlist page.
- Shortlisting from a list without opening the item.
- A mark on the other pages that shows what is shortlisted. The star on the item's own screen shows it.
- Dragging items into your own order.
- Example items on the shortlist. You add them yourself in the manual check.
- Colors, icons and other visual design. This uses Flutter's standard look.

## How you will check it

`manual-check.md` will have the exact commands, using the Windows window. You should be able to:

- shortlist a to-do, a strategy, a subtask and a routine, and see all four on the Shortlist page and still on their own pages;
- open a goal and a project, and see no star button there;
- tick a to-do there, undo it, and find it back on the shortlist;
- tick it again, put it back from the archive, and see that it is not on the shortlist;
- mark a routine as done, and see it leave the shortlist but stay on Routines;
- snooze a project and archive another, and see their shortlisted subtasks stay;
- give one item 1 day, another 2 and another 10, and see them listed with the fewest days first and the right sign in each circle;
- open the 2-day and 10-day items, and read "More decay" and "Less decay";
- reset the decay of an item, and see that the button is then off for that item;
- change a shortlisted item, and see that its days left stay the same;
- change the decay setting, and see the items without their own number follow it;
- close the app, open it again, and land on the same shortlist;
- look again the next day, and see that the 1-day item is gone and the 2-day item's circle is half full. This is the only check that takes a day.

The checks you put off for phases 4, 5 and 6 can still be done at any time. This change adds the star button to the screens they cover.

## Done when

All of the above is true, the automated tests pass, and you have accepted the change. The specs are then updated and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
