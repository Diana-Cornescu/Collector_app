# Collector — Project Scoping Doc

*A single place to capture everything that needs or wants doing. Android app. No AI/ML/LLM components planned as of yet.

---

## 0. Project Summary

- **Problem:** To-dos and ideas get scattered across notes, emails, chat messages, and multiple sticky notes. There's no single, fast place to dump something the moment it comes to mind, so things get lost or forgotten.
- **Why it matters / impact:** Reduces mental load and "where did I put that?" friction. One trusted inbox you can empty your head into and reliably retrieve from.
- **Proposed approach:** A lightweight Android app that acts as a capture inbox. Content is organized under four top-level types — **Long-Term Goals** (with strategies), **Projects** (with subtasks; end date optional), one-off **To-dos**, and no-schedule **Routines** — all captured into one consolidated inbox. Capture and consolidation only; scheduling/planning is deliberately out of scope.
- **Primary success metric:** After ~a month of use, you've stopped writing to-dos on sticky notes or paper entirely — every to-do and idea goes into Collector first.
- **Key risks / unknowns:**
  - *Digital clutter:* the inbox could become the very mess you're escaping — just digital — if one-off to-dos pile up faster than you clear them.
  - *Scope creep:* the shortlist / decay mechanics pulling Collector into planner ("assigner") territory.
  - *Unknown — decay speed:* how fast shortlisted items should decay isn't known up front; learned through use. Mitigated by making the decay rate a configurable setting with a per-item override.

---

## 1. Problem Framing & Success Metrics

### User / Problem
The underlying problem is **fragmented capture**. When a to-do or idea occurs to you, it currently goes wherever is nearest — a note, an email to self, a to-do list, your head — and ends up scattered and hard to retrieve. Collector solves the *capture* half of getting-things-done: one centralized, low-friction place to drop anything that needs or wants doing, so it's consolidated and easy to find later.

The user is **you** (personal productivity tool, single user to start).

### Scope — what Collector is and is NOT
- **Is:** capture, consolidation, organization, and retrieval of tasks and projects.
- **Is NOT:** the "assigner" — planning/scheduling when to actually do things in your day. That's a separate concern (and possibly a separate future app or major rework to this one). Keeping the two apart is the core design principle for now.

### Goal
Collector succeeds if:
1. **Everything lives in one place** — every to-do and idea goes into Collector, not scattered across notes, email, and sticky notes.
2. **Capture is near-instant** — dropping something in takes a few seconds at most.
3. **Anything is findable again** — you can retrieve any item by browsing its goal or project.
4. **One-off to-dos get a real home** — the loose to-dos that usually end up on sticky notes and paper scraps finally have a reliable, centralized place. *(Possibly the most important of the four — those one-offs are the main source of clutter over time.)*

### Stakeholders
Solo project — you own product, design, and engineering.

**Builder profile:** you build largely by **directing Claude Code** (instructing what you want, as in this session) rather than hand-writing everything. You've already built an Android app on your phone this way. Comfortable stack: **Flutter**, **Drift**, and **SQLite**. This favors a stack you already know over learning native Kotlin from scratch.

### Prior Work
Current workaround: to-dos spread across notes apps, email, and to-do lists. _(Optionally note any specific apps you've tried and what didn't work about them — informs what Collector must do better.)_

### Item types & structure
Four **top-level types**, all at the same level, all captured into the one consolidated inbox:

- **Goals:** long-term, ongoing aims (finance, health, "get a job"). Children are **strategies** — the different approaches you might take. For "get a job," strategies could be networking, or résumé tailoring, etc. Each strategy is saved as its own line, carrying a **status** (not tried / trying / closed), an **optional outcome** indicator (worked / didn't / mixed), and **optional free-text notes**, such as *why* it worked or didn't — almost an experiment log of approaches. **Closed** means tried and finished with, and closing a strategy archives it. A strategy can also have an optional **check-in date**: a day to look at how it's going, not a deadline. The outcome and notes can be filled in at any status.
- **Projects:** concrete undertakings with a defined thing to finish (e.g. "build the Collector app"). Children are **subtasks / steps** toward completion. A project **can** have an **end date but doesn't need one** (optional). It can optionally **link to a goal** it serves, and is then listed on that goal's page too, but can also stand alone. Ticking the last subtask doesn't finish the project: you **archive it yourself** when it's done.
- **To-dos:** one-off loose items that need no umbrella category — "remember to take out this package." Dropped straight into the inbox. **Ticking a to-do off removes it from the pool for good → it goes to archive.**
- **Routines:** repeatable things with **no fixed schedule** (deliberate — set recurring dates have never worked for you). You tick a routine when you actually do it; instead of vanishing it **returns to the routines list showing "last done X days ago,"** sorted by time-since-last-done so the stalest float to the top and freshly-done ones sink. One you have never done sits at the very top. If you forgot to tick one, you can correct the day it was last done. Nothing nags you on a set day — you just see at a glance what's getting stale (e.g. laundry). Pull one onto the active shortlist when it's time; it slides back afterward.

**What "done" means (this is what keeps the pool clean):**
- One-off **To-do** ticked → leaves the pool permanently → **archive**.
- **Subtask** ticked → **archive**, kept with its project.
- **Routine** ticked → **stays**, its "last done" updates, and it re-sorts by staleness.
- So the main inbox holds only open things, finished one-offs are archived out of sight, and only routines quietly resurface — no two-month-old "done" clutter mixed in with subtly-repeating items.

**Goal vs. project:** goals are the higher, ongoing direction; projects are concrete, finite undertakings (an end date is optional). They can be linked but don't have to be.

### Notes (a separate kind of entry)
**Notes** are free-text jottings — a different kind of thing from the four action types above (not a to-do). An idea for a project that isn't actionable yet, context, inspiration. Just text and an optional title, with none of the extra fields (no priority, due date, or done state). A note needs a title or some text.
- A note is **linked to a project**, **linked to a goal**, or left **miscellaneous** (unlinked) — those are the three cases. If it fits neither a project nor a goal, it's a miscellaneous note.
- **No main screen of its own.** A note is listed on the page of the project or goal it's attached to. The unlinked ones are in **Miscellaneous notes**, which opens from the Inbox. The latest edited is always first.
- Carries the usual metadata (created / last-edited dates, etc.).
- **v1 is text only.** *(Attaching **photos** to a note — e.g. a snap of something already handwritten, or visual inspiration tagged to a project/goal — is noted as a possible future addition, not v1.)*

*(UI / visual design — icons, colors, how the types are distinguished on screen — is deliberately left for later and not decided here.)*

### Item actions & attributes
Apply across item types:
- **Actions:** **archive**, edit, delete. (Archiving matters especially for strategies — keep a record of what was tried and what worked, without cluttering the active view.) Any item can be archived by hand, routines included, and unarchived later.
- **Destructive actions need confirmation:** anything that permanently removes data, such as a delete, first opens a confirmation window that says what will be removed, including any children. Archiving can be undone, so it doesn't need one.
- **What a delete or archive affects:**
  - Deleting a goal deletes its strategies; deleting a project deletes its subtasks.
  - Projects linked to a deleted goal stay and become standalone. Notes on a deleted goal or project stay and become miscellaneous.
  - A deleted item also leaves the shortlist.
  - Archiving a goal or project leaves its children attached and unchanged, so they come back with it. Projects linked to an archived goal stay active.
- **Snooze** (goals and projects): a yes/no setting that puts something on hold. When snooze is off, the goal or project is **active**, which is how every new one starts. Unlike archiving, snoozing means you still intend to come back to it. Snoozing a goal does not change the projects linked to it.
- **Optional attributes** (none required):
  - **Priority**, expressed as flags — **none, one flag, or two flags** (an escalating urgency marker; two flags = most urgent): to-dos, subtasks, and strategies.
  - **Due date:** to-dos and subtasks.
  - **Check-in date:** strategies.
  - Projects have their optional end date instead. Goals and routines have no priority or dates: goals are ongoing, and routines deliberately have no schedule.
- **Links:** optional project ↔ goal linkage.

### Active shortlist (separate screen)
A page for **what's actively on your plate right now**, and the one the app opens on. It is part of Collector and not planning: it only shows what you chose, with no dates or times to do things.

- **What can be on it:** to-dos, strategies, subtasks and routines, because those are what you can act on. A whole goal or project cannot. A shortlisted item also stays on its own page.
- **Decaying priority:** an item drops off by itself after a number of days, so the list never accumulates clutter. The days count from when you added it. You can reset them once, and nothing else extends them.
- **How many days** is a setting, from 1 to 30, that starts at 3. An item can have its **own number of days** instead, so it can decay faster or slower than the rest.
- **What you see:** the days left on each item, with the fewest first.
- **Leaving early:** an item also leaves when you take it off, finish it, archive it or delete it. Archiving or snoozing a goal or project has no effect on its shortlisted strategies or subtasks. An item put back from the archive does not return to the shortlist.

### Input and Output
- **Input:** items the user types/dictates in — a title, plus any optional attributes for its type (§1), assigned to a project or left loose.
- **Output:** organized, retrievable lists — the inbox, items by project, and search/filter to pull something back out.
- **Data stored:** the items themselves (goal / strategy / project / subtask / to-do / routine text, relationships, created & edited dates, done / not-done state). _(Where: see Data & Storage below — likely on-device/local.)_

### Constraints

| Constraint            | Target | Notes                                                        |
| --------------------- | ------ | ------------------------------------------------------------ |
| Platform              | Android | Built for your Android phone                                |
| Capture speed         |        | Must be fast — ideally droppable in a few seconds           |
| Offline               | Yes    | Fully offline in v1 — no internet required                  |
| Privacy / data        | On-device | Data is stored on the phone; no accounts and no backend (v1). Android's built-in backup stays on as a safety net, so a copy may be kept in your Google account. |
| Performance           |        | Snappy with a large/growing list of items                   |
| Home-screen widgets   | Limited (accepted) | Built in Flutter, not Android's native widget toolkit, so home-screen widgets require extra native bridging — we've chosen not to prioritize them (the phone currently uses none). Remain possible later via `home_widget`. |

### Success Metrics
- **Primary metric:** after ~a month of use, you've stopped writing to-dos on sticky notes or paper entirely — everything goes into Collector first. (Simple and measurable.)
- **Supporting signals:**
  - **Capture friction:** time/taps from "open app" to "item saved."
  - **Adoption / trust:** do things still leak into notes, email, or paper — or is Collector the single source?
  - **Retrieval:** can you find any given item quickly by browsing its goal/project.

### Checklist
- [ ] The problem (fragmented capture) is worth solving.
- [ ] Goals/metrics align with how you actually work.
- [ ] Scope line (capture, not scheduling) is clear and agreed.
- [ ] Key decisions recorded where they belong (proposals under `docs/changes/`, per the project workflow — not mixed into this spec).

---

## 2. Core Features / Functionality
- Capture an item quickly (a goal, project, or one-off to-do).
- Four top-level types: **Goals** with **strategies**, **Projects** with **subtasks**, one-off **To-dos**, and no-schedule **Routines**.
- Track strategies under a goal: mark what you're trying, what's closed and what has/hasn't worked (experiment log).
- Done semantics: one-off to-dos archive on completion; routines return to a **routines list sorted by "last done"** (stalest on top).
- Link a project to a goal it serves (optional — projects can stand alone).
- **Notes:** free-text jottings linked to a goal or project, or left miscellaneous — for ideas that aren't to-dos yet (text only in v1).
- **Snooze** a goal or project to put it on hold; with snooze off, it is active.
- Item actions: **archive**, edit, delete — with a confirmation window before anything destructive.
- Optional per-item attributes: **priority** (none / one flag / two flags) on to-dos, subtasks, and strategies; a **due date** on to-dos and subtasks; a **check-in date** on strategies.
- **Active shortlist** screen with **decaying priority** — items drop off by themselves after a number of days *(see §1)*.
- **Export your data** as a **SQL dump** to a location you choose (e.g. a cloud folder like Google Drive) — a portable, durable record you control.
- **(Wanted, likely later):** home-screen **quick-capture widget** and **local reminders** — see the stack note in §6.
- **Seed / dummy data (development):** the development version of the app fills empty tables with **example** items, so screens show realistic content while building and I'm not re-typing gibberish every launch. Each type's examples arrive in the phase that builds that type. A **dev convenience** — easy to turn off, and never added to the real version of the app.

### Navigation & retrieval (how you get items back out)
- **Primary view = browse by goal and project.** This is the original vision and the main way to find things — you scroll through your goals and projects — *not* a search-first design. The app itself opens on the shortlist, which holds what you are working on now.
- **Snoozed goals and projects sit at the bottom**, under a "Snoozed" heading, below the active ones.
- **User-controlled pins at the top of each page.** You choose which to-dos, goals, projects and routines to pin. A pinned item stays on its own page (Inbox, Goals, Projects or Routines), at the top of the list with a pin icon, so you see it without scrolling. A pinned goal or project that is snoozed is at the top of the "Snoozed" part instead. You can pin and unpin whenever you like. **Up to 4 pins on each page** to start. One limit covers all four pages, and you can change it in Settings, from 1 to 10. An archived item loses its pin.
- The loose **inbox** (unclassified one-off to-dos) remains its own place to land and clear.
- **Search bar:** liked as a way to quickly find an idea and see where it's filed — but **deferred, not a v1 priority.** Revisit later.
- **Filtering by type / priority is set aside:** because each goal or project contains many children with *different* priorities, filtering the top-level rows by a single priority doesn't map cleanly. Will require further brainstorming if necessary — but **deferred & not a priority.
- **Priority sorts *within* a section:** inside a given goal or project, higher-priority children sort to the top. So priority shapes the order of items within a category rather than filtering across the top-level list. *(Priority stays an optional per-item attribute — see §1.)*

---

## 3. Data & Storage

### v1 decision
- **Local SQLite via Drift (the Flutter/Dart persistence layer) on the phone — fully offline: no internet, no accounts, no backend.** Priority is getting a working prototype.
- **Backup:** Android's built-in app backup stays on. When backup is enabled on the phone, Android saves a copy of the app's data to your Google account and restores it when the app is reinstalled. It is a safety net, not a guarantee: Android decides when it runs and keeps only the latest copy.
- **Export:** the user can export their data as a **SQL dump** and **choose where it goes** — the destination is up to them (e.g. a cloud folder like Google Drive for a durable off-app record, or anywhere else). Lets data survive a reset, reinstall, or device change.

### Architecture principle: data access layer  *(core decision, adopted from v1)*
All reading and writing of data goes through a **data access layer** — a middleman interface. Screens and business logic ask it for what they need (e.g. "give me the open tasks"); they **never read or write the database directly**.

- **How it works:** the inbox screen asks the data access layer for open tasks. Today that layer reads the local Drift/SQLite database. Later, you write a second implementation that calls your backend API (with a local cache) and plug it in — the screen never knows the difference. One swap, nothing else breaks.
- **Why adopt it now:** this single habit is what makes the future backend + web migration cheap. It costs almost nothing to build in up front and is painful to retrofit later.
- Pair it with **UUID primary keys** (records from different devices won't collide once sync exists) and **clean, serializable models** (they map straight to JSON over an API).

### Data model (entities & fields)
Each item type is its **own table** — they're distinct enough to warrant it. All access goes through the data access layer (above). This is the full v1 model; each table is created in the phase that builds it (§9).

**Shared fields on every item** (goal, strategy, project, subtask, to-do, routine): `id` (UUID PK), `title`, `archived`, `created_at`, `last_edited_at`.

- **Goal** — top-level aim; `pinned`, `snooze`. Has many strategies.
- **Strategy** (child of a goal) — `goal_id` FK, `status` (not tried / trying / closed; closed → archived), optional `outcome` (worked / didn't / mixed), optional `outcome_detail` (free-text notes), `priority` (none / 1 flag / 2 flags), optional `check_in_date`.
- **Project** — optional `end_date`, optional `goal_id` FK (may serve a goal), `pinned`, `snooze`. Has many subtasks.
- **Subtask** (child of a project) — `project_id` FK, `done`, optional `due_date`, `priority` (none / 1 flag / 2 flags). (Done → archived.)
- **To-do** — standalone one-off; `done`, optional `due_date`, `priority` (none / 1 flag / 2 flags), `pinned`. (Done → archived.)
- **Routine** — repeatable, no schedule; `last_done` timestamp (blank until first done), `pinned`. (Done updates `last_done`; ticking never archives it.)
- **Note** — free-text entry (`content`) with an optional `title`, and an optional `goal_id` FK or `project_id` FK, never both. With neither, it is miscellaneous. Text only in v1. Also carries `id`, `archived`, `created_at`, `last_edited_at`.
- **Shortlist** — a **separate table** so it can hold several item types: `item_type` (to-do / strategy / subtask / routine) + `item_id` (which item it points to), which together are its PK, optional `decay_override` (per-item), `added_at`, and `reset_at` (blank until its decay is reset). Drives the decaying priority.
- **Settings** — app-wide, one row per setting: `name` (PK) and `value` (text). The settings are `max_pins` (default 4) and `default_decay_days` (default 3). Both editable, not hard-coded. A setting that was never changed has no row, and its default applies.

**Pins:** the `pinned` flag on goals, projects, to-dos, and routines. Each of the four types can have up to `max_pins` pinned items.

#### Entity-relationship diagram

The diagram source lives in its own file — **[`diagrams/data-model.mmd`](diagrams/data-model.mmd)** — so the code is easy to edit and re-render without touching this doc. It's [Mermaid](https://mermaid.js.org) `erDiagram` syntax; open it in any Mermaid-aware viewer (VS Code with the Mermaid extension, GitHub, or paste into mermaid.live) to view or update it.

*`SHORTLIST` references items polymorphically (a type label + id) rather than with a fixed foreign key, so it stands alone in the diagram.*
### Future direction & migration path
Eventually: a **proper backend** and a **web version**. Not built in v1+, but a few cheap choices now keep that door open without slowing the prototype down:

- **Data access layer:** all reading and writing of data sits behind an interface; the UI and business logic never touch SQLite directly. Later, swap the implementation from "local SQLite" to "backend API (with a local cache)" without rewriting the rest of the app. This one habit is the whole game.
- **UUID primary keys** (not auto-increment integers), so records created on different devices won't collide once sync exists.
- **Clean, serializable domain models** kept separate from raw DB rows — they map naturally to JSON over an API later.
- **Business logic** (decaying priority, staleness sort, archive rules) lives in a plain layer, not in the UI — so it's portable and testable.

---

## 4. Robustness & Data Safety

| Concern | Approach |
|---|---|
| Error handling | What happens if a save fails, or the app is closed mid-entry? Don't lose the item. |
| Data integrity | Items and their project links stay consistent; no orphaned subtasks or strategies (delete rules in §1). |
| Accidental deletion | A confirmation window before any destructive action. |
| Backup / recovery | Android's built-in backup as an automatic safety net, plus a user-initiated **SQL export** to a location of their choice (e.g. a cloud folder); data survives reinstall / device change. |
| Input validation | Handle empty entries, very long text, etc. gracefully. |

### Checklist
- [ ] Captured items are never silently lost.
- [ ] Data model stays consistent (no orphaned subtasks).
- [ ] There is a backup/export path.

---

## 5. Testing

| Test Type | Description |
|---|---|
| Unit tests | Data model logic: create/edit/delete, project↔subtask relationships. |
| Integration tests | Full flows: capture → organize → retrieve → complete. |
| Representative task suite | Real usage scenarios, simple to complex (e.g. dump 20 items fast, then reorganize). |

### Checklist
- [ ] Core data logic has unit tests.
- [ ] Main user flows are covered end-to-end.
- [ ] Edge cases handled (empty states, large lists).

---

## 6. UI & Deployment

### User Interface

| Aspect | Approach |
|---|---|
| Platform / framework | **Flutter (Dart)** — chosen for existing familiarity and a shared path to web later; **Drift** over SQLite for storage |
| Key interactions | Fast capture (a prominent "add" action), browse inbox and projects, open a project to see subtasks, mark done, search. |
| Design priority | Speed and simplicity of capture above all. |
| Widgets & reminders | Wanted features (home-screen quick-capture widget, local reminders) — see stack note below. |

### Home-screen widgets & reminders — stack note
Both are wanted, so it's worth flagging where the Flutter choice has friction:

- **Notifications / reminders:** well supported in Flutter (`flutter_local_notifications`). Local scheduled reminders need no backend. The caveats — exact-alarm permission on Android 12+, and OEM battery-savers (Samsung/Xiaomi) delaying alarms — hit native and Flutter equally, so this is **not** a reason to prefer native.
- **Home-screen widgets:** the one real friction point. Android home-screen widgets **cannot be drawn by Flutter** — Android requires them built natively (RemoteViews / Jetpack Glance, in Kotlin). In Flutter you use the `home_widget` package to bridge data and taps between Dart and a small native widget you still write in Kotlin. It's a well-trodden, doable pattern, but it's where Flutter's "everything in Dart" breaks down.
  - *Important:* a home-screen widget is a constrained sandbox **regardless of stack** — even native apps are limited to RemoteViews there — so the real extra cost in Flutter is the bridge plus a small native slice, **not** the widget's capabilities.
- **Status:** Flutter + Drift is the chosen stack. The home-screen-widget limitation is accepted and recorded as a **constraint** (see §1) — widgets aren't a priority (the phone currently uses none). If they ever become important, they stay doable via `home_widget`, just with extra native work.

### Deployment / Distribution

| Aspect | Approach |
|---|---|
| Build | Flutter SDK (`flutter build apk`); Android Studio or VS Code as IDE |
| Install | Side-load the APK to your own phone to start; Play Store later only if you want. |
| CI/CD | Optional for a solo project — nice-to-have, not required early. |

### Checklist
- [ ] Capture is fast and front-and-center in the UI.
- [ ] You can install and run it on your phone.
- [ ] Clear setup instructions in the README.

---

## 7. Monitoring & Error Analysis
*(Lightweight for a personal app.)*
- Crash reporting (even just logs / a simple crash catcher).
- A way to notice and fix bugs as you use it daily.

---

## 8. Code Quality & Repository Structure
_(Flutter project — rough shape; designed so it can later grow into the monorepo in §10.)_

```
collector/
├── lib/
│   ├── data/            # Drift database, models, data access layer
│   ├── domain/          # business logic: decay, staleness sort, archive rules
│   ├── ui/              # screens, widgets
│   └── main.dart
├── test/                # unit & integration tests
├── docs/                # this doc, decisions, diagrams
└── README.md
```

*Later (monorepo):* move this into `app/` and add `web/` (if the web UI diverges) and `backend/` beside it — see §10.

- [ ] No hardcoded values — config where it belongs.
- [ ] Modular, readable code.
- [ ] README: overview, setup (clone → run), key decisions.

---

## 9. Build Phases

Build order only — the "what" and the sequence, deliberately **no dates and no detailed steps**. The "how and when" lives in the proposals under `docs/changes/`, so nothing goes stale in two places. Each phase is roughly one numbered change, and adds only the tables, fields, and example data it needs.

1. **Skeleton** — Flutter project + Drift + the data access layer. No item tables or real screens yet.
2. **To-dos / quick capture** — fast capture of a to-do into the inbox. *(Quick capture and to-dos are the same phase.)*
3. **Goals & strategies.**
4. **Projects & subtasks.**
5. **Routines.**
6. **Pinning** — with the pin-limit setting.
7. **Shortlist** — with the decaying priority and its decay setting.
8. **Notes.**
9. **Export** — SQL dump to a location you choose.
10. **Release** — the first real version on your phone: choose its signing key, install it, and test that a backup restores. Until then, only the development version is used.

Scoping & design is complete; the build starts at phase 1.

---

## 10. Future Developments / Long-Term Plan
*(Not in scope for the prototype — captured here so it isn't forgotten.)*

- **Grow into a monorepo** with app, web, and backend as separate, self-contained top-level folders. No need to start a fresh repo — this one can *become* the monorepo: move the current project into `app/` (or `mobile/`), then add `web/` and `backend/` alongside it.
- **Proper backend** (replacing/augmenting local storage — see the §3 migration path) to enable sync and the web version.
- **Web version** of Collector.
  - *Given the Flutter stack:* the mobile app and web frontend are the **same codebase with two build targets**, so `app` and `web` largely collapse into one Flutter project — a separate `web/` folder is only needed if the web UI diverges enough to justify its own code. The `backend/` stays separate regardless.
- **Photos in notes:** attach an image (a photo of a handwritten note, or visual inspiration) to a note, tagged to a project or goal. Considered for a later version — v1 notes are text only.
- **Strategy outcome as a timeline:** instead of a single detail field, log **dated entries** per strategy — friction points, what clicked, how it's going over time. A richer flow than one text box; captured so it isn't forgotten. v1 keeps the single optional `outcome_detail` field.
- **Possible later:** iOS build (Flutter gives this largely for free), notifications, richer retrieval/filtering.

---

## 11. Appendix
- Links to repo, diagrams, etc. _(TBD)_
