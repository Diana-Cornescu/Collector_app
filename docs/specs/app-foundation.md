# App foundation

## Opening the app

- The app shows a progress circle while the database opens, then the [inbox](todos.md).
- If the database cannot open, a page says "The database could not be opened" and shows the technical cause. A damaged database file is left as it is, not replaced.
- The app works without internet.

## Data

- Data is stored in a database file on the phone and stays there when the app is closed.
- The database is at version 2. It holds to-dos and the text not yet added from the capture box.
- Updating the app upgrades an older database to the current version.
- The database refuses a child item whose parent does not exist.
- Screens get data only through the data access layer, never from the database directly.

## Versions

| | Collector Dev | Collector |
|---|---|---|
| Purpose | development | real use |
| Data | its own database | its own database |
| Android's built-in backup | off | on |
| Internet permission | yes, needed by Flutter's development tools | no |

Both can be installed on the same phone.
