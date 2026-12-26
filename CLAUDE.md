# Collector

Read this first. It defines how this project is organized and how to work in it. The source of truth lives in files, not in whatever happens to be in the last session's context — keep the files current.

## How we work

- **`docs/scoping.md`** — project-level why and what. The source of constraints. *(The scoping doc.)*
- **`docs/specs/`** — how the system behaves today. One file per capability. Created and filled in as features are actually built.
- **`docs/changes/`** — one numbered folder per proposed change (`0001-short-name/`, `0002-.../`), each containing:
  - `proposal.md` — why, and what changes.
  - `tasks.md` — the steps, worked in order.
  - `design.md` — how (only for larger changes).
  - `manual-check.md` — written when the change is done: a short summary, **how to run it** (exact build / launch / test commands), the manual behavior checklist (verify by using the app), and the test record (tests run + any that failed and were rewritten to pass).
  - Pictures of the screens, e.g. `0002-inbox.png` (Rule 9).
- **`docs/diagrams/`** — diagram source files (e.g. `data-model.mmd`), edited in one place and linked from the scoping doc.
- **`docs/changes/archive/`** — completed changes, moved here once done.
- **`docs/outstanding/`** — my own notes and annotated screenshots. Off limits to Claude (Rule 10).

## Rules

1. **No implementation code until there is a proposal in `docs/changes/` that I have approved.** If I ask for code without one, write the proposal first and ask.
2. **Tests first.** For each change, write the unit tests **before** the implementation code — cover expected behavior *and* edge cases, not just the happy path. Writing them up front forces the thinking and avoids weak, always-pass tests bolted on at the end. Add more tests as features grow, and **run the tests after each task**, making them pass before moving to the next task. Test only what the app itself does: no tests for setup, folder locations or other development tooling.
3. **Work the task list in order, one task at a time. After each task, stop so I can commit it.** Once its tests pass, tick it in `tasks.md`, tell me it's done, and give me the commit message. I make every commit myself; continue when I say so.
   - Start the message with `draft: `, then a short present-tense summary, e.g. `draft: add to-do table`. Keep it short, with nothing redundant.
   - The step at the end of a change that updates the scoping doc, the diagrams and `manual-check.md` is one commit: `review: update docs for ` and the phase's short name, e.g. `review: update docs for to-dos`.
   - This stop is only for the commit. The full review is at the end of the change, when I go through the manual checklist and make the commit that confirms the phase.
4. **At the end of each change, write one file — `manual-check.md`, in the change folder — so nothing important is lost in the console. It contains, in order:**
   - a **very short plain-English summary** of what changed;
   - **how to run it** — the exact commands/steps to rebuild, launch the app, and run the tests on my machine, so I can do the checks myself without asking in another chat. Write this fresh **per change, from what that change actually needs** (judged case by case) — not a fixed block copied forward from an earlier phase; it may match a previous phase or differ. Use `flutter run -d windows` by default, and ask for the phone only for checks that need one;
   - a **manual checklist** — the specific behaviors I should see when I use the app, written so I can tick each one by *using* it, not by reading code;
   - a **test record** — confirmation the automated tests were run, and if any failed, which ones failed and were rewritten to pass.
   I verify by behavior, not by reading code — so keep all of it clear to a non-coder.
5. **When I say the manual checklist passed, update `docs/specs/` to match what is now true, and move the change folder to `docs/changes/archive/`.** Then give me the message for the final commit, so these edits go into it. It is `complete phase: ` and the phase's short name, e.g. `complete phase: to-dos`.
6. **Specs describe behavior. Proposals record decisions. Don't mix them.** (Decisions do not belong in the scoping doc or the specs.)
7. **Keep the documentation in step with the spec at all times.**
8. **`pubspec.yaml` is the package requirements file. Keep it current.** Add, update, or remove a package in the same task that needs it, with a short comment saying what it's for. Remove packages nothing uses. `pubspec.lock` records the exact versions and is committed with it.
9. **Save every picture of the app in the change folder.** When a task changes how a screen looks, take a picture of it, show it to me, and save it there, named with the change number and the screen, e.g. `0002-inbox.png`. The pictures are archived with the folder, as a record of how the app looked over time.
10. **`docs/outstanding/` is mine.** Only I edit what is in it. Don't open anything there, act on it, or let it influence a proposal or the build, unless I ask you to use it. Proposals come from the scoping doc and what I say in chat.
