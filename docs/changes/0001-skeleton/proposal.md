# 0001 Skeleton

**Status:** built. Waiting for your check with [manual-check.md](manual-check.md).
**Covers:** phase 1 in [section 9 of the scoping doc](../../scoping.md#9-build-phases).

## Why

Every later phase needs an app that installs on your phone and a safe place to save things. This change builds and tests that base by itself, so phase 2 can be about capturing to-dos.

It also sets the things that are awkward to change once your real to-dos are in the app: the app's identity on the phone, how the database is upgraded without losing data, and the rule that screens never touch the database directly.

## What changes

1. **A Flutter app that installs and opens on your phone.** It has one temporary page that says whether the database is ready. Phase 2 replaces it.
2. **An empty database** that opens offline and can be upgraded safely by each later phase.
3. **The repository layer**, with one small repository that reports the database's status to that page. Each later phase adds its own repository the same way.
4. **Two versions of the app**, a real one and a development one, which install side by side with separate data. Example data will only ever go into the development one.
5. **Android's built-in backup left on** for the real version.

## What comes later

Each phase adds only the tables, fields and example data it needs.

| Phase | Adds to the database | Example data |
|---|---|---|
| 1. Skeleton (this one) | nothing | none |
| 2. To-dos | to-dos, with priority and due date | to-dos |
| 3. Goals and strategies | goals; strategies, with priority and check-in date | goals, strategies |
| 4. Projects and subtasks | projects, with the goal link; subtasks, with priority and due date | projects, subtasks |
| 5. Routines | routines | routines |
| 6. Pinning | the pinned field; settings, with the pin limit | some pinned items |
| 7. Shortlist | the shortlist; the decay setting | shortlisted items |
| 8. Notes | notes | notes |
| 9. Export | nothing | none |

The confirmation window before a delete first appears in phase 2, with the first thing you can delete. Every later phase uses it too.

## Good to know about the backup

- It only works if backup is turned on in your phone's settings.
- Android chooses when it runs: at most about once a day, normally on Wi-Fi while the phone is idle. Anything added since the last backup can be lost.
- It keeps only the latest copy, and stops if the app's data passes 25 MB, which is far more than text items should need.
- Restoring only works for an app signed with the same key. This change creates that key, and **you will need to keep a copy of it somewhere safe.**

Source: [Android's Auto Backup guide](https://developer.android.com/identity/data/autobackup), except the signing point, which the guide does not cover and I will confirm by testing a restore in phase 2, once there is data to restore.

## How you will check it

`manual-check.md` will have the exact commands. You should be able to see that:

- the development app opens and says the database is ready;
- it says the same after you close and reopen it;
- the real version installs beside it, under a different name;
- both open in airplane mode;
- the automated tests pass.

## Done when

All of the above is true and you have accepted the change. The spec is then written and this folder moves to `archive/`.

See [design.md](design.md) for how it is built and [tasks.md](tasks.md) for the steps.
