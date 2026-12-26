# 0008 Notes: design

This follows the earlier designs, mainly [0004](../0004-projects-subtasks/design.md). Only what is new is described here.

## Database: version 9

**`notes`** is new:

| Column | Stored as | Rules |
|---|---|---|
| `id` | text | primary key, a UUID |
| `title` | text | optional; not blank if there is one |
| `content` | text | can be empty only if there is a title |
| `goal_id` | text | optional; a goal's id, set to blank when that goal is deleted |
| `project_id` | text | optional; a project's id, set to blank when that project is deleted |
| `archived` | yes/no | starts as no |
| `created_at`, `last_edited_at` | date and time | in UTC |

A check refuses a note with both a goal and a project. `goal_id` and `project_id` each get an index.

**This differs from the scoping doc and the diagram** in two ways. They have no title for notes, and they have `linked_type` and `linked_id` for the link. With one column for each kind of link, the database itself makes sure that the goal or project exists, and makes the note miscellaneous when it is deleted. Projects already link to goals this way. The shortlist could not do this because its rows can point to four types. A note is miscellaneous when both columns are blank, so that needs no value of its own.

The upgrade from version 8 creates the table and its indexes and changes nothing else. A snapshot of version 9 is saved.

## Shared code first

Notes archive, put back, delete and list like the other types, but their title is optional and they also have `content`. So that nothing is written twice:

- **Tables:** `title` moves out of the columns every table shares, into a layer that all types except notes use. The existing tables must come out exactly as they are, which the saved snapshots check.
- **Domain:** messages and the delete window need a name for every item. A note's name is its title or, without one, the first line of its text that is not blank, such as "Archived: Cedar lasts longer than pine". The name is worked out and never saved as the title.
- **Edit page:** the title box can be made optional, and each type can decide what is needed to save. For the other types a title stays required. Unsaved changes, archiving, putting back and deleting stay shared.

## Rules in `domain/`

- **Title:** cleaned up like every other title. A blank one is saved as no title.
- **Text:** spaces and blank lines at both ends are removed. Everything between is kept as typed, line breaks included. There is no length limit.
- **A note needs a title or some text.** Saving one with neither is refused.
- **Link:** a goal, a project or nothing, as one value, so code outside the data layer cannot give a note both.
- **Order:** last edited first, then id. Every change counts as an edit, including a new link, archiving and putting back. Losing its link because a goal or project was deleted does not.

## Data access

- **Notes:** live lists for one goal, one project and the miscellaneous ones, each split into open and archived; add; edit the title, text and link together; archive, put back and delete.
- **Loading a note** also loads the title of its goal or project and whether that is archived, as projects do for their goal.
- **Goals and projects** also load how many notes they have, archived ones included, for the delete window.
- Linking to a goal or project that no longer exists is refused by the database, and the usual message shows.

## Screens

- **Goal page:** strategies, projects, notes, then "Archived". **Project page:** subtasks, notes, then "Archived". "Notes" shows only when there are open ones. Archived notes are under the existing "Archived" heading together with the archived strategies or subtasks, latest first, with a note icon.
- **Miscellaneous notes page:** opened from the Inbox. It lists the open notes and a folded "Archived" heading, like a goal's page, so it needs no separate archive page and archived notes can be read in full. When there are no open notes, a message says how to add one.
- **Note screen:** one screen for new and existing notes. A new one has no archive or delete button, and leaving it empty asks nothing. The title box is above the text box, marked "Title (optional)", and Enter in it moves to the text. The text box grows with the text and the whole screen scrolls. For a new note the keyboard opens at once in the text box, so a title never slows you down. For an existing note it opens only when a box is tapped.
- **"Linked to" box:** "None", then goals, then projects, each alphabetical and labeled with its kind, such as "Goal: Grow vegetables". A linked goal or project that is archived stays chosen, marked "(archived)". If the goals or projects cannot be loaded, the box says so and the note keeps its link.
- **Buttons at the top:** the Inbox then has three, and the pages of goals and projects have three. Both are checked at phone width, also with a long title.

## Example notes

Six, some with a title and some without: three miscellaneous, one of them long and one archived; two on the example goal "Grow vegetables"; and one on the example project "Build a garden bed". A linked example is left out if its goal or project is missing or archived.

## Tests

As before, data access tests run against real SQLite and screen tests use stand-in data access.
