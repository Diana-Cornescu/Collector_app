# changes/

One **numbered folder per proposed change**: `0001-short-name/`, `0002-short-name/`, …

Each change folder contains:
- `proposal.md` — why, and what changes. **Must be approved before any code is written** (Rule 1).
- `tasks.md` — the steps, worked in order. Tests are written **before** the code and run after each task (stop for review at the end of the change, not after each task).
- `design.md` — how (only for larger changes).
- `manual-check.md` — written when the change is done: a short summary, how to run it (exact build / launch / test commands), the manual behavior checklist (verify by using the app), and the test record (tests run + any that failed and were rewritten to pass).

When a change is done: deliver `manual-check.md`; once accepted, update `specs/` to match what's now true and move the whole folder into `changes/archive/`.

No open changes yet.
