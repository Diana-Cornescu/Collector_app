# 0001 Skeleton: design

## Layout

The Flutter project sits at the project root beside `docs/`, as in section 8 of the scoping doc.

```
lib/
├── main.dart      opens the database, passes repositories to the UI
├── domain/        plain models, repository interfaces, business rules
├── data/          Drift database, repository implementations
└── ui/            the temporary status page
test/
```

`domain/` imports neither Drift nor Flutter. `ui/` never imports `data/`. `main.dart` is the one place that connects them, so a later backend replaces `data/` alone. A test checks these import rules.

## Packages

Latest versions on pub.dev in December 2026:

| Package | Version | Used for |
|---|---|---|
| `drift` | 2.36.0 | database |
| `drift_flutter` | 0.3.1 | opening the database file on the phone |
| `drift_dev`, `build_runner` | 2.36.0, 2.17.2 | code generation, development only |

The project is built with Flutter 3.50.4, the latest stable version, and needs that or newer. New Flutter projects also include `material_ui`, which holds the standard buttons, pages and text styles. SQLite comes with the `sqlite3` package that Drift depends on, so `sqlite3_flutter_libs` (now end-of-life) is not added directly. No state-management or dependency-injection package is needed for one page.

## Database

- It starts at schema version 1 with no tables.
- Foreign keys are switched on every time it opens, because SQLite ignores them otherwise.
- Each later phase raises the version and adds an upgrade step. A snapshot of every version is saved, so each upgrade can be tested to keep existing data.

## Repository

`DatabaseStatusRepository` is an interface in `domain/`, implemented in `data/`. It reports whether the database opened and its schema version. The status page depends only on the interface, and shows a readable message if opening fails.

## Development and real versions

Debug builds get the app id suffix `.dev` and the name "Collector Dev", so they have their own database and install beside the real app.

The app id is `dev.snz.collector`. It should not change after phase 2, because Android treats a new id as a new app with an empty database.

The release build does not request internet permission. Android's backup runs outside the app and does not need it.

## Backup and signing

- `allowBackup` is on for the real version and off for the development one.
- The database file is in the app's documents folder, which Android's backup includes by default.
- The real version is signed with its own key, not Flutter's default debug key, which differs on every computer. An update signed with another key will not install over the app. The key and its password stay out of the project folder and out of git, in `.collector-signing` in your user folder. `tool/create_signing_key.dart` creates them once and refuses to replace them. A release build without the key stops with a message.
- The real version is installed with `adb install -r`, which keeps its data. `flutter install` removes the old app and its data first.

## Conventions for later phases

None of this is built now. It is written down so every table follows the same rules.

- **Ids** are random UUIDs stored as text.
- **Timestamps** are stored in UTC as ISO text. Due, end and check-in dates are plain `YYYY-MM-DD` dates, so they cannot shift with the time zone.
- **Status, outcome and type labels** are stored as words, not numbers, so reordering them in code cannot corrupt saved data and the SQL export stays readable.
- **Repositories** return plain models that convert to and from JSON, never Drift rows. Lists are live streams.
- **Deletes** run in one transaction with everything they affect, so either all of it happens or none does. The rules are in section 1 of the scoping doc.
- **Example data** is added only in the development version, and only to empty tables. It can be turned off with `--dart-define=SEED=false`.

## Tests

Database tests run against real SQLite, not a mock.
