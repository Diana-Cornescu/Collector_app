# Collector

Read this first. It defines how this project is organized and how to work in it. The source of truth lives in files, not in whatever happens to be in the last session's context — keep the files current.

## How we work

- **`docs/scoping.md`** — project-level why and what. The source of constraints. *(The scoping doc.)*
- **`docs/specs/`** — how the system behaves today. One file per capability. Created and filled in as features are actually built.
- **`docs/changes/`** — one numbered folder per proposed change (`0001-short-name/`, `0002-.../`), each containing:
  - `proposal.md` — why, and what changes.
  - `tasks.md` — the steps, worked in order.
  - `design.md` — how (only for larger changes).
- **`docs/changes/archive/`** — completed changes, moved here once done.

## Rules

1. **No implementation code until there is a proposal in `docs/changes/` that I have approved.** If I ask for code without one, write the proposal first and ask.
2. **Work the task list in order, one task at a time. Stop after each for review.**
3. **When a change is complete, update `docs/specs/` to match what is now true, and move the change folder to `docs/changes/archive/`.**
4. **Specs describe behavior. Proposals record decisions. Don't mix them.** (Decisions do not belong in the scoping doc or the specs.)
5. **Keep the documentation in step with the spec at all times.**

## Current state (keep this short and current)

- **Stage:** scoping. No code written yet. `docs/scoping.md` is the current source of truth.
- **Planned stack:** Flutter + Drift (local SQLite), fully offline for v1. Repository/data-access layer from day one so the DB can later be swapped for a backend.
- **`docs/specs/` and `docs/changes/`** are empty scaffolding, ready for the first approved change.

## Repository layout

```
Collector_app/
├── CLAUDE.md          ← this file (the only thing at root besides docs/)
└── docs/
    ├── scoping.md
    ├── specs/
    └── changes/
        └── archive/
```
