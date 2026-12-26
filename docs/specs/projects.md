# Projects and subtasks

A project is something to finish in several steps. It has a title and can have an end date. It can be linked to one [goal](goals.md), and can be snoozed, which puts it on hold. A project that is not snoozed is active.

A subtask is one step of a project and always belongs to one. Like a [to-do](todos.md), it has a title, and can have one or two flags and a due date.

## Projects page

- The Projects tab lists the active projects, then the snoozed ones under a "Snoozed" heading. Both are in alphabetical order, ignoring capital letters, with [pinned](pinning.md) projects first in each.
- Each row shows the first two lines of the title, how many open subtasks the project has, and the end date.
- An end date before today is red. A row says "Subtask overdue" when an open subtask has a due date before today. Snoozed projects show neither. This is worked out again when the app returns to the screen.
- The page says so when there are no projects.

## A project's page

- Tapping a project opens its page. It shows the end date and the goal, if there are any, above the subtasks. An archived goal is marked "(archived)".
- Subtasks with two flags come first, then one flag, then none. In each group the first added is first. Due dates do not affect the order.
- Each row shows the first two lines of the title, the due date and the flags. A due date before today is red.
- Archived subtasks are under an "Archived" heading, latest first. It is folded up until tapped, and shows only when there are some. A ticked one has a ticked checkbox, and one archived by hand has an archive icon. Their due dates are never red.
- The page says so when there are no open subtasks.

## Adding

- The box at the bottom of the Projects page adds a project. It takes only a title, with the same rules as a to-do's. A new project is active, with no end date or goal.
- The box at the bottom of a project's page adds a subtask, and works like the one in the inbox. A subtask can be due after the project's end date.
- Text, flags and dates that have not been added yet are lost when the page or the app is closed.

## Ticking off

- Ticking a subtask marks it as done and archives it. "Undo" shows for a few seconds and brings it back.
- Unticking it under "Archived" also puts it back, with its flags and due date unchanged.
- Ticking the last subtask does not change the project.

## Editing

- The pencil on a project's page opens it for changing the title, end date and goal, and for snoozing, archiving or deleting. Snoozing does not change its subtasks.
- The goal is chosen from "None" and the goals that are not archived, in alphabetical order, snoozed ones included. A linked goal that is archived stays chosen until another choice is saved.
- Tapping a subtask opens it. The title, flags and due date can be changed, also when it is archived.
- The star button on a subtask's page puts it on the [shortlist](shortlist.md). A project has no star.
- Changes are kept only when saved. Leaving, archiving or putting back with unsaved changes asks before discarding them.

## Archiving

- A subtask can be archived by hand without being marked as done, and an archived one can be put back.
- Archiving a project takes its subtasks out of view with it, unchanged. The button at the top right of the Projects page opens the project archive, latest first, where projects can be put back or deleted but not opened.
- "Undo" shows for a few seconds after archiving.

## Deleting

- Deleting always asks first, in a window that names the project or subtask. It cannot be undone.
- Deleting a project deletes all its subtasks. The window says how many, archived ones included. Its goal is not affected.

## When something goes wrong

- If a change cannot be saved, a message says so and nothing is lost: the project or subtask stays as it was, and typed text stays in place.
- If a list cannot be loaded, the page says so and shows the technical cause. If the goals cannot be loaded while editing a project, the goal box says so and the project keeps its goal.

## Example projects

- Collector Dev adds five example projects, four of them with subtasks, when it starts with no projects at all, archived ones included. One is linked to the example goal "Grow vegetables", if that goal is there and not archived. This can be turned off when running the app, together with the other examples.
- The real version never adds them.
