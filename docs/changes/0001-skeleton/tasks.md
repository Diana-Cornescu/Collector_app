# 0001 Skeleton: tasks

Worked in order, straight through, once the proposal is approved. In each task the tests are written before the code, and all tests pass before the next task starts.

- [x] **1. Create the Flutter project.** Android only, at the project root, with the packages and folders from the design. Start version history (git) if the folder has none.
  - Tests: the import rules between `domain/`, `data/` and `ui/`.
- [x] **2. Set up the two versions.** App id, separate development version, signing key for the real version, and backup on for the real version only.
  - Check: both build; the real one has backup on, no internet permission, and is signed with its own key; the key is not in the project folder.
- [x] **3. Database.**
  - Tests: opens when no file exists; opens again after closing; starts at version 1; foreign keys are on after every open; a damaged file gives a clear error and is not overwritten.
  - Save the version 1 schema snapshot.
- [x] **4. Status repository.**
  - Tests: reports ready with the right version; reports a failure when the database cannot open.
- [x] **5. Temporary status page.**
  - Tests: shows loading, ready and failed states, using a stand-in repository with no database.
- [x] **6. Finish.** Run the full test suite, then stop for review after writing:
  - `README.md` at the project root: what the app is and how to set it up on a new computer.
  - `manual-check.md` in this folder: how to run and check this change.

After you accept: write the spec in `docs/specs/` and move this folder to `docs/changes/archive/`.
