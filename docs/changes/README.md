# changes/

One **numbered folder per proposed change**: `0001-short-name/`, `0002-short-name/`, …

Each change folder contains:
- `proposal.md` — why, and what changes. **Must be approved before any code is written** (Rule 1).
- `tasks.md` — the steps, worked in order. Tests are written **before** the code and run after each task. Each task is its own `draft: ` commit; the full review is at the end of the change (Rule 3).
- `design.md` — how (only for larger changes).
- `manual-check.md` — written when the change is done: a short summary, how to run it (exact build / launch / test commands), the manual behavior checklist (verify by using the app), and the test record (tests run + any that failed and were rewritten to pass).
- Pictures of the screens it added or changed, e.g. `0002-inbox.png` (Rule 9).

`outstanding-thoughts.md` holds the project owner's own notes. Only they edit it, and Claude does not read it unless asked (Rule 10).

When a change is done: deliver `manual-check.md`; once the checklist passes, update `specs/` to match what's now true and move the whole folder into `changes/archive/`, before the final commit (Rule 5).
