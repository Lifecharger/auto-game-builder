# Auto Game Builder: product document

What the product is today. How to work on it: `CLAUDE.md`. How it looks: `design/art-bible.md`. Endpoints: `docs/api.md`. Installing: `README.md` and `AGENT_SETUP_GUIDE.md`.

## 1. In short

Auto Game Builder (AGB) runs a small game studio from one computer: it knows every project in a folder, lets AI agents work through each project's task list, builds the games and ships them to Google Play and the App Store. A phone app is the remote control.

| | |
|---|---|
| Status | live on Google Play; the iPhone app is built by the same tool; open source, GPL v3 |
| Server | Python, FastAPI, SQLite, port 8000; macOS, Windows, Linux |
| App | Flutter: Android, iPhone, Windows; package `com.lifecharger.appmanager` (old internal name "App Manager", it must stay) |
| Folder of the app | `app/` (`pubspec.yaml` is there) |
| Audience | solo developers and small teams who keep several games alive; general, not for children |
| Money | free; one optional donation in Settings (`donate_support`), it unlocks nothing; no ads |

Other people run their own copy. A change must work for a stranger with a different computer, engine, agent and older settings file.

## 2. How the parts talk

```
Phone app --X-API-Key--> Cloudflare Worker --> Cloudflare Tunnel --> server (FastAPI)
                         fixed address          address changes        |-- SQLite
                         checks key + signature                        |-- project folders
                                                                       |-- AI agents, engines, stores
```

- The tunnel address changes at every start. The server signs it (HMAC) and stores it in Cloudflare KV; the worker checks the signature. The phone keeps one address.
- On the same network the app can also use the server address directly.
- Data goes down (server to app), actions go up. The app keeps a cache so it opens at once, but the server is always right.
- Live updates: the server writes every change to an operation log and streams it (`/api/events`); the app asks for everything after its last number when it reconnects. `/api/sync` gives a full or partial snapshot.

## 3. The main loop

1. The server finds or creates a project under `projects_root` and detects its engine.
2. The user, a review or an AI run writes tasks into the project's `tasklist.json`.
3. An AI agent works through the tasks: once, for one task, or in a loop.
4. The user presses Build: AGB raises the version, builds, uploads and makes the release commit. Finished tasks become `built`.
5. The user tests on a phone, then promotes the same build or sends it to review.
6. Player reports and store states come back into the app. Go to 2.

## 4. The app

Bottom bar in **Code** mode:

| Tab | What it does |
|---|---|
| Dashboard | one card per project: engine, version, build state, task counts, every active Play track and the App Store state; scan, create, brainstorm |
| Issues | tasks of a project with filters and attachments; run one task or all pending ones; studio reviews; idea generation |
| Reports & Logs | three parts: player reports, notes from automations, run and build logs |
| Control | automation loops: agent, interval, session length, MCP servers, start, stop; reset server |
| Settings | connection and pairing, account, language, theme, users, donation |

**Delivery** mode (switch in the app, admin only) has the tabs Delivery, Buckets and Settings; see section 11.

A project's detail page holds build and store actions, links, MCP servers and the documents: design document, `CLAUDE.md`, `AGENTS.md` and art bible, each readable, editable and improvable by an AI.

First start: intro, sign-in choice, connection. Three ways in:
- **Without an account:** everything works, the server list stays on the device.
- **Google or Apple sign-in:** the server list is kept in the user's own Drive or account, so a new phone finds it. Apple accounts can be deleted in the app.
- **Try demo:** the whole app on sample data, no server and no network. Actions are simulated and forgotten on leaving. Every new feature must also work here (`app/lib/services/demo/`).

An Android app installed from Google Play asks for an update when a newer version exists; when the store cannot be asked, it opens normally.

## 5. Projects

- Engines: Flutter, Godot 4, Unity 6, Phaser with Capacitor, React Native, Python, custom. Marker files and their order: `server/config/constants.py`.
- A new project gets a folder, a task list and a first `CLAUDE.md`.
- AGB owns some files in a project: `tasklist.json`, `task_archives/`, `task_attachments/`, `auto_build_logs/`, `mcp_config.json`.
- After a crash, projects left in `building` or `fixing` return to `idle` and builds left `running` become `failed` at the next start.

## 6. Tasks and issues

- **Task:** lives in the project's `tasklist.json`. Type: issue, bug, fix, feature, idea. Priority: normal or urgent. It can wait for other tasks (`depends_on`) and hold pictures and PDFs (limits in `docs/api.md`).
- Statuses: `pending`, `in_progress`, `partial`, then `completed`, `built`, `divided` (split into smaller ones) or `failed`; old ones are `archived`.
- `built` means: finished **and** inside a real build. It has its own purple mark.
- The last 100 finished tasks stay in the list, older ones move to `task_archives/`. Nothing is deleted.
- Writes are atomic with a backup copy and a lock per file. The server sets all times; clients never use their own clock.
- **Issue:** a record in the database that goes to the AutoFix queue: an agent fixes it at once and the result is stored. A session lasts 20 minutes at most by default and waits for the internet.
- **Studio reviews** (11 kinds, e.g. design, code, balance, assets, performance) create a rich task from the knowledge files in `server/config/studio/`.

## 7. AI agents

Agents: Claude Code, Gemini CLI, Codex CLI, and a local model through Aider and Ollama. The user chooses per project and per run. No agent is required for building and shipping.

| Run | Started by | Ends |
|---|---|---|
| Automation loop | Control tab, start | repeats after a pause until stopped; each session has a time limit |
| One run | "run once" | after one session |
| One task | Run on a task | when the task is done or failed |
| Issue fix | a new issue | after the fix |
| Build fix | a failed or hung build | then the build is tried again |

**What a run knows.** A run starts without memory. Every prompt therefore begins with the order to read the project's documents in full: `CLAUDE.md` (Claude) or `AGENTS.md` (all others), then `gdd.md`, then `design/art-bible.md`, whichever exist. Only the names are in the prompt, never the content; the local agent gets the files as read-only files. This also holds for a prompt the user wrote. Code: `server/core/agent_docs.py`.

The scripts in `server/automations/` are written anew at each start. A run never raises a version, commits or uploads; it asks AGB for a build.

**MCP servers:** a list in `server/config/mcp_servers.json`, chosen per project. Presets exist for pixel art, sound, 3D models, device tests, Unity, Godot and Cloudflare. `server/config/app_mcp.json` keeps the choice.

## 8. Building and shipping

- Targets per engine: `BUILD_TARGETS` in `server/core/deploy_engine.py`. `dual` builds the Android bundle, then the iPhone archive, with one version number. iPhone builds need macOS with Xcode.
- An upload for a project that lives on both stores builds both, so versions never drift. Switches: `single_store` per build, `deploy.sync_both_stores` for the server.
- Phases: queued, version, build, sign, upload, commit and push. A failed build is retried up to two times, with an AI fix in between; an upload is tried three times. "Retry upload" sends the last bundle without a new build.
- One heavy job at a time: builds, Unity reviews and local picture tagging share one lane (`gpu_lane`). The queue is visible and waiting items can be cancelled.
- A cancel ends the build's own process tree. The project stays reserved until the worker has really stopped.
- Tracks: `internal`, `alpha`, `beta`, `production`, on Apple mapped to TestFlight and the App Store.
- **Promote:** the same build moves to a higher track without a new build, with an optional staged rollout. On Apple, promote attaches a TestFlight build to the version; sending to review is a separate step that needs an explicit confirmation.
- A project has one Play promotion at a time. It runs on the server and stays readable as "running", so a long release gate or a closed app does not lose it. After a broken connection the server tries twice more; it never publishes twice without reading the track first (`play_retry.py`).
- **Lower tracks follow** a higher one, so no tester stays on an older version (`play_levelling.py`; switch `deploy.level_lower_tracks`).
- **Release gate:** before production the exact bundle is checked: no test ad ids, and the project's own `release_gate.sh` when it has one. The last 3 bundles per project are kept (`release_archive/`).
- **Store status:** read after an upload, every 6 hours and on pull-to-refresh, then remembered. If a store does not answer, the last state stays with the error beside it.
- Either store can be switched off for the whole server (`platforms`).
- Symbols of Flutter builds are kept per version, so crash reports stay readable.
- **Unity editor review:** runs one static editor method headless with a time limit. No version, no build, no commit.

## 9. Users

- The key in `settings.json` is the admin. The admin can add members; a member's key is shown once and stored as a hash.
- A member sees and changes only their own projects; others answer 404. Server-wide things answer 403.
- A member's projects stay inside their own `projects_root`.
- Pairing: the app scans a QR code. The server gives the key only for a one-time code that is valid for 10 minutes; five wrong codes block it.

## 10. Data

| What | Where |
|---|---|
| Projects, issues, builds, sessions, users, store status, notes, reports | `server/app_manager.db` (SQLite, WAL) |
| Settings and keys | `server/config/settings.json`, `mcp_servers.json` (git-ignored) |
| Operation log and other running state | `server/data/` |
| Server log | `server/api/server_crash.log`, split at 10 MB, 5 old parts kept; private values in addresses are hidden |

Must stay loadable: every older database (migrations only add steps), every older `settings.json` (unknown sections are ignored), every `tasklist.json`, and requests from older app versions.

The database still has unused tables of removed features (`pipeline_*`, `asset_catalog`). They stay: dropping them would delete a user's data.

## 11. Optional parts for games with their own Cloudflare storage

- **Buckets:** browse R2 buckets, check cache headers, copy, compare, and delete with a typed confirmation. Never by prefix. Every deletion is logged.
- **Delivery:** switches which tagged pictures an app may show, and a block list, live without an app update. Pictures are tagged by a local Ollama model.
- **Player reports:** `workers/game-reports` collects reports from games; the server pulls them, keeps them and removes them from the worker. Reports of Google's pre-launch test robot are marked and shown only under "Robots", "Closed" and "All"; reports from a version that was not public yet carry a "test build" tag (`report_marks.py`).
- **Purchase check:** `workers/iap-verifier` verifies store receipts for games.

They are off until `settings.json` names an address; `settings.example.json` shows the shape. Notes: `design/delivery_normalizer.md`, `design/r2_kontrol.md`.

## 12. Privacy

The app sends anonymous usage events: a random install number, screen names, action names, error types. Never project names, texts, addresses or keys. It can be switched off. Purchases are only ever the donation.

## 13. Languages

20: en, es, es-419, pt-BR, pt-PT, fr, de, it, ja, ko, ru, tr, ar, hi, id, zh-TW, pl, nl, vi, th. Store texts for all of them: `app/store/listing/`. Server messages and logs are English.

## 14. Removed, must not come back

- **Asset generation:** creating pictures, characters, cards, colouring pages, music and videos inside AGB, with its screens, endpoints, queue and settings. Games make their art elsewhere; AGB manages, builds and ships. The helper scripts in `tools/` and the MCP presets stay, agents may use them.
- The chat screen of the app. The endpoint `/api/chat` still exists for other clients.
- A second, older build engine. `deploy_engine.py` is the only one.

## 15. Known limits

- One build at a time per server.
- React Native, Python and custom projects have tasks, documents and AI runs, but AGB does not build them.
- Unity uploads to Google Play only.
- The server must run on a computer that is awake and signed in.
- A Unity review and a running build are lost when the server restarts; the build is then marked failed.
