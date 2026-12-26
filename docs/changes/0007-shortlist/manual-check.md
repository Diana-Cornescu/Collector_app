# 0007 Shortlist: manual check

## What changed

A new Shortlist page holds what you are working on now, and the app opens on it. You add a to-do, strategy, subtask or routine with the star button on its own screen. It drops off by itself after 3 days. The circle on each row shows how many days are left. You can change the days for one item, or for all of them in Settings.

## How to run it

Use PowerShell, in the project folder. You don't need the phone.

**1. Run the tests.** The last line should say "All tests passed!"

```
flutter test
```

**2. Open the app in a Windows window.**

```
flutter run -d windows
```

This updates the database already in `dev_data` and keeps everything in it. The shortlist starts empty. The names below are from the examples. If you have changed or deleted those, use any others, or start fresh: close the app, delete the `dev_data` folder and run the command again. That also deletes anything you added in the Windows window. Press `q` in PowerShell to close the app.

Go through the checklist from top to bottom, because later checks use what you did before. The last part needs the next day.

## Checklist

**Adding**

- [ ] The app opens on Shortlist, the fifth button at the bottom, and it says "Your shortlist is empty". Everything you had before is still on the other pages.
- [ ] Inbox: tap "Buy light bulbs", then the star at the top. The star fills in. Go back: it is still in the Inbox.
- [ ] Goals: open "Grow vegetables". There is no star on that page, or behind its pencil. Tap "Start the seeds indoors" and star it.
- [ ] Projects: open "Build a garden bed". There is no star there either. Tap "Order the wood" and star it.
- [ ] Routines: tap "Do the laundry" and star it.
- [ ] Shortlist: all four are there. Each says what it is and has a full circle with a 3 in it.

**Finishing and undoing**

- [ ] Tick "Buy light bulbs" on the Shortlist. It leaves. Tap "Undo": it is back, with a 3.
- [ ] Tick it again and let the message go away. In the Inbox, open the archive and put it back. It is in the Inbox but not on the Shortlist. Star it again.
- [ ] Tick "Start the seeds indoors". It leaves, and a message says it is closed. Tap "Undo": it is back.
- [ ] Mark "Do the laundry" as done. It leaves the Shortlist, and Routines says "Last done today". Star it again.
- [ ] Snooze "Build a garden bed" with its pencil. "Order the wood" stays on the Shortlist. Turn snooze off.
- [ ] Archive "Build a garden bed". "Order the wood" still stays. Put the project back from the archive.

**Days for one item**

- [ ] Tap the circle of "Buy light bulbs". A small window says "3 days left" and "The default". Lower it to 1 and tap "Done". It is at the top, with a 1.
- [ ] Give "Order the wood" 2 days and "Start the seeds indoors" 10. The order is now light bulbs (1), wood (2), laundry (3), seeds (10).
- [ ] Tap "Order the wood". At the top it says "More decay: stays 2 days instead of 3". Change its title and save. It still has a 2.
- [ ] Tap "Start the seeds indoors". It says "Less decay: stays 10 days instead of 3".
- [ ] Tap "Do the laundry". It says nothing about decay.
- [ ] In the window of "Start the seeds indoors", tap "Reset decay". The button turns off and says "Decay was reset". Close the window and open it again: it is still off.
- [ ] In the same window, tap "Use the default". It goes to 3 days.
- [ ] In the window of "Do the laundry", tap "Take off the shortlist". It is gone from there but still on Routines.

**The setting**

- [ ] Open Settings with the gear button. "Decay" is below the pin limit and says 3. Raise it to 5 and go back. "Start the seeds indoors" has a 5. The light bulbs and the wood still have 1 and 2.
- [ ] Set it back to 3.

**Closing the app**

- [ ] Close the app and open it again. It opens on the Shortlist, which is as you left it.

**The next day**

- [ ] "Buy light bulbs" is gone from the Shortlist, but still in the Inbox.
- [ ] "Order the wood" has a 1, and its circle is half full. "Start the seeds indoors" has a 2, and its circle is two thirds full.
- [ ] In Settings, lower the decay to 1. "Start the seeds indoors" leaves the Shortlist. Raise it to 3 before you switch to another window: it is back, with a 2. (Coming back to the app clears what dropped off, so after that it would not return.)
- [ ] In the window of "Order the wood", tap "Reset decay". It has a 2 and a full circle again.

## Test record

- **Automated tests:** 689 run, 689 pass. The code check (`flutter analyze`) finds no problems.
- **Failed first, then rewritten:** three of the new tests. One looked for the days left in the wrong part of a row, one checked the list a moment before it was redrawn, and one looked for the bare circle after the number was added on top of it. In all three the test was wrong and the app was right.
- **Older tests that were changed:** the ones that name the database version now expect version 8, and the one for the first page expects the Shortlist instead of the Inbox. The Settings tests now look at one setting at a time, because there are two. Others were given the new shortlist part so they still run. None were loosened to make them pass.
- **Upgrade:** tests upgrade databases from every earlier version to version 8, and check that everything saved is kept, with an empty shortlist.
- **On Windows:** not run by Claude. The checklist above is the first full check there.
