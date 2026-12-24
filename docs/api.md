# API reference

Source of truth: `server/api/server.py`. Update this file in the same task as a route.
Every `/api` call needs the `X-API-Key` header, except `/api/health` and pairing.
Errors: `{"detail": "readable message"}` with a fitting HTTP status.

### Health & Dashboard
| Method | Path | Body / Params | Response |
|--------|------|---------------|----------|
| GET | `/` | — | `{name, version, status}` |
| GET | `/api/health` | — | `{status:"ok", time:ISO}` |
| GET | `/api/dashboard` | — | Full stats for all apps |
| GET | `/api/events` | `?client_id&last_seq` | live event stream; optional header `X-Client-Email` labels the client (never in the address) |
| POST | `/api/events/ack` | `{client_id, last_seq}` | — |
| GET | `/api/sync` | `?since=ISO_TIMESTAMP` | `{apps, issues, builds, sessions, deleted, server_time}` — omit `since` for full initial sync |

### Apps (CRUD)
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/apps` | `?include_archived=bool` |
| GET | `/api/apps/{app_id}` | — (app dicts include `last_build_status`, `last_upload_track` (`internal`·`alpha`·`beta`·`production`, `''` = never uploaded), `last_upload_at` and `task_status{total,pending,in_progress,completed,built,divided,failed,urgent,blocked}`) |
| POST | `/api/apps` | `{name, app_type, fix_strategy}` |
| PATCH | `/api/apps/{app_id}` | `{notes, status, publish_status, fix_strategy, package_name, project_path, app_type, github_url, play_store_url, website_url, console_url, apple_app_id, app_store_url}` |
| POST | `/api/apps/scan` | — registers new folders under `projects_root` and refreshes the engine of known ones |
| GET | `/api/apps/{app_id}/icon` | — |
| POST | `/api/apps/{app_id}/detect-engine` | — → `{app_type, previous, changed}` (re-reads the engine from disk) |

### Users & access (multi-user)
Every `/api` key resolves to a user. The `settings.json` key is the admin (user 1); other keys live in the `users` table as SHA-256 hashes and are shown once at creation. Members see and act only on apps they own (`apps.owner_user_id`); another user's app answers **404**. Every route not listed for members in `server/core/access.py` is admin-only (**403**), so new server-wide routes stay admin-only by default.

| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/me` | — → `{id, name, role, is_admin}` |
| GET | `/api/users` | admin — list (never keys) with `app_count` |
| POST | `/api/users` | admin — `{name, role='member', projects_root}` → `{user, api_key}` (key shown once) |
| PATCH | `/api/users/{user_id}` | admin — `{name, projects_root, active}` |
| POST | `/api/users/{user_id}/deactivate` | admin |
| POST | `/api/users/{user_id}/rotate-key` | admin → `{user, api_key}` (old key dies) |
| GET | `/api/play-accounts` | admin — names from settings `paths.play_accounts` |

- Admin-only app fields on `PATCH /api/apps/{id}`: `owner_user_id`, `play_account` (`""` = default `service_account_key`), `git_ssh_key_path` (deploy key for the release push).
- A member's new app goes under its `users.projects_root`; a member's `project_path` must stay inside it.
- Builds record `started_by_user_id` (`started_by` name in build dicts). The build queue stays global.
- CLI on the server: `python server/tools/users.py add --name "..." --role member --projects-root <dir>` (prints the key + pairing code once), `list`, `rotate --id N`, `deactivate --id N`, `set-root --id N --path <dir>`, `assign-app --app-id A --user-id N`.

### Pairing
`GET /api/pair` gives the pairing data for the QR code. It needs `?code=` with the short one-time code that the server prints on its console and in its log; a call without it makes a fresh code. Too many wrong codes block that code.

### Issues
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/issues` | `?app_id=int&status=str` |
| GET | `/api/issues/{issue_id}` | — |
| POST | `/api/issues` | `{app_id, title, description, category, priority, source, assigned_ai}` |
| PATCH | `/api/issues/{issue_id}` | `{title, description, category, priority, status, assigned_ai, fix_prompt}` |
| DELETE | `/api/issues/{issue_id}` | — |

### Tasks (tasklist.json per app)
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/apps/{app_id}/tasks` | `?status=str` |
| GET | `/api/apps/{app_id}/tasks/status` | — (task statistics) |
| POST | `/api/apps/{app_id}/tasks` | `{app_id, title, description, task_type, priority, attachments}` — attachments = base64 list (PDF · PNG · JPEG · GIF · WEBP, max 10; 25 MB per PDF, 10 MB per image); 120 s timeout |
| GET | `/api/apps/{app_id}/tasks/{task_id}/attachments/{index}` | — (serves the stored file with its own media type) |
| PATCH | `/api/apps/{app_id}/tasks/{task_id}` | any field — server stamps `updated_at`; `started_at` on entering `in_progress` (cleared on reset to `pending`); `completed_at` on a finished status. Clients compute elapsed/stuck time from `started_at`, never a local clock |
| DELETE | `/api/apps/{app_id}/tasks/{task_id}` | — |
| GET | `/api/apps/{app_id}/tasks/search` | `?q=words&limit=100` — searches active and archived tasks, answers included |
| POST | `/api/apps/{app_id}/tasks/archive` | — (force-archive, keeps last 100; the server also sweeps every app every 6 h) |
| POST | `/api/apps/{app_id}/tasks/{task_id}/run` | — (run AI on task) |

### Builds & Deploy
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/builds` | `?app_id=int&limit=20` |
| GET | `/api/builds/{build_id}` | — |
| GET | `/api/apps/{app_id}/build-targets` | — |
| POST | `/api/apps/{app_id}/deploy` | `{track, build_target, upload, single_store=false}` — with `upload`, an app that is on both stores is built for both unless `single_store` is true or `deploy.sync_both_stores` is off |
| POST | `/api/apps/{app_id}/deploy/cancel` | — |
| POST | `/api/apps/{app_id}/deploy/retry-upload` | — (retry AAB upload, no rebuild; 404 = no such app or no finished bundle, 409 = a build or upload is running) |
| GET | `/api/apps/{app_id}/deploy/status` | — |

**Multi-Platform & Dual Deploy (Android & iOS)**:
- `build_target` options for Flutter: `apk`, `aab`, `exe`, `web`, `ios`, and `dual` (Dual AAB + iOS).
- In `dual` mode, AGB builds Android AAB (+ Google Play upload if enabled) and then iOS IPA (+ App Store Connect upload if enabled) sequentially to prevent Gradle/Xcode lock collisions.
- Unified tracks map across both platforms: `internal` (Play Internal & TestFlight Internal), `alpha`/`beta` (Play Closed/Open & TestFlight External), and `production` (Google Play Production & Apple App Store).
- **Lower Play tracks follow** (`server/core/play_levelling.py`): when a deploy upload, a retry-upload or a promote writes a release to a Play track, every LOWER track (internal < alpha and custom closed tracks < beta < production) whose highest versionCode is below the new one gets the same versionCodes in the same edit, before the commit (status `completed`, target's name and release notes; `draft` when the target is a draft). Never a downgrade, never a higher or same-level track; tracks with no release and tracks whose releases are all `halted` are skipped; form-factor tracks (`wear:`...) are never touched. If Play refuses the commit, the lower tracks are put back and the release is committed on its own. The deploy message names them: `Deployed to alpha: v1.0.17+23 (internal levelled to 23)`; promotes record a `level` row in `store_promotions`. Switch: `settings.json` `deploy.level_lower_tracks` (default `true`, read live).
- Apple App Store Connect API integration is encapsulated in `server/core/apple_manager.py` (JWT auth with `AuthKey_*.p8`, automated bundle ID registration, fastlane sigh profile generation, and xcrun altool uploads). All credentials remain gitignored in `settings.json["apple"]` and the local keys folder.

### Store status & promote without rebuild
What Google Play and App Store Connect hold per app is read and remembered in the `store_status` table (`server/core/store_status.py`): Play tracks (production, beta, alpha, internal) with versionCode / versionName / release status, TestFlight builds (version, build, processing and beta state) and App Store versions (state, attached build). Refreshed after every finished upload (Play after 30 s, Apple after 20 min), by a background sweep of stores older than 6 h (checked every 15 min, 2 s between apps), and on demand. A failed refresh keeps the last data next to its `error`. App dicts carry it as `store_status: {play, apple}`; each store has `display` = the highest version found, labelled with its track (same version on several tracks: production > beta > alpha > internal on Play, live > review > testflight on Apple), plus the full `entries` list. Every promote / attach / submit is recorded in `store_promotions` (who, when, from, to, version) and logged.

| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/apps/{app_id}/store-status` | — → `{app_id, play, apple}` (remembered data, no store call) |
| POST | `/api/apps/{app_id}/store-status/refresh` | — refresh now (forced) → `{app_id, play, apple}` |
| POST | `/api/store-status/refresh` | — pull-to-refresh: the caller's apps in the background; apps read in the last 5 min are skipped → `{queued}` |
| POST | `/api/apps/{app_id}/promote` | `{store:"play", from, to, rollout?}` copies the live release of `from` to `to` through an edit (no rebuild; `rollout` 0..1 = staged). Production runs the release gate first, which can take many minutes: the call waits, or with `background: true` answers **202** `{ok, store, status:"running", promotion_id}` at once. A second Play promotion of the same app while one runs answers **409**. `{store:"apple", build_id?}` attaches the highest valid TestFlight build (or `build_id`) to the editable App Store version, creating it when missing; never submits → `{ok, result, store_status}` |
| POST | `/api/apps/{app_id}/submit-for-review` | `{confirm: true}` (required) — Apple only, the owner's explicit action → `{ok, result, store_status}` |
| GET | `/api/apps/{app_id}/promotions` | `?limit=50` — promote history, newest first; `status` is `running`, `ok` or `failed` (with `error`) |

Errors: 400 = the request cannot work (no live release on the source track, no processed build, ...); 502 = Google / Apple refused, with their message. Members may use these on their own apps.

The phone app also has a demo mode ("Try demo" before pairing): `app/lib/services/demo/` answers every request in memory with sample data (no network); actions are simulated.

### Platform switches
`GET` / `PUT /api/settings/platforms` `{android, apple}` — admin. A platform that is off refuses builds, uploads and promotes with **409**.

### Reports and notes
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/reports` | player reports pulled from your reports worker; `?status=open\|closed\|robots\|all`. `robot: true` = sent by Google's pre-launch test (an emulator, and everything else from the same install); such a report is not in `open`. `test_build: true` = the version was not public yet when it was sent |
| GET | `/api/reports/count` | `{open, robots, total}`; `open` counts no robots |
| POST | `/api/reports/pull` | pull now (admin) |
| GET | `/api/reports/{report_id}/shot/{index}` | screenshot |
| PATCH / DELETE | `/api/reports/{report_id}` | close, reopen, delete |
| GET / POST | `/api/notices`, GET `/api/notices/count` | notes from automations `{source, title, body, key}`; the same `key` replaces the older note |
| PATCH / DELETE | `/api/notices/{notice_id}` | `{read}` |

### Unity editor reviews

- `POST /api/apps/{app_id}/unity-review` with `{method, timeout_seconds}` queues a bounded batch editor review in the shared GPU lane and returns `op_id`. The project static method must exit Unity with a meaningful code. No version increment, commit, build artifact, or upload is performed.
- `GET /api/unity-reviews/{op_id}` returns queued/running/completed/failed and the project review log path. Completion means exit code zero; inspect the project assertions and screenshots too. Active review operations are held in memory and must finish before restarting AGB.

### Automations
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/sessions` | `?app_id=int&status=str&limit=50` |
| POST | `/api/automations` | `{app_id, ai_agent, interval_minutes, prompt, max_session_minutes, mcp_servers}` |
| GET | `/api/automations` | — |
| PATCH | `/api/automations/{app_id}` | partial update |
| DELETE | `/api/automations/{app_id}` | — |
| POST | `/api/automations/{app_id}/start` | — |
| POST | `/api/automations/{app_id}/stop` | — |
| POST | `/api/automations/{app_id}/run-once` | — |
| GET | `/api/automations/{app_id}/status` | — |

### MCP Configuration
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/apps/{app_id}/mcp` | — |
| PUT | `/api/apps/{app_id}/mcp` | `{mcp_servers: [names]}` |
| POST | `/api/mcp/servers` | add server |
| DELETE | `/api/mcp/servers/{name}` | — |
| GET | `/api/mcp/presets` | — |
| POST | `/api/mcp/presets/auto-setup` | — |
| POST | `/api/mcp/presets/{name}/enable` | `{api_key}` (optional) |
| DELETE | `/api/mcp/presets/{name}` | — |

### AI Chat
| Method | Path | Body | Response |
|--------|------|------|----------|
| POST | `/api/chat` | `{question, agent, app_id, context, session_id, history, model}` | `{response, session_id}` |

Available agents: `claude`, `gemini`, `codex`, `local`

### GDD & CLAUDE.md & AGENTS.md & Art Bible
| Method | Path | Body |
|--------|------|------|
| GET | `/api/apps/{app_id}/gdd` | — |
| PUT | `/api/apps/{app_id}/gdd` | `{content}` |
| GET | `/api/apps/{app_id}/claude-md` | — → `{content:"..."}` |
| PUT | `/api/apps/{app_id}/claude-md` | `{content:"..."}` → `{status:"ok"}` |
| GET | `/api/apps/{app_id}/agents-md` | — → `{content, exists}` (reads project-root `AGENTS.md`) |
| PUT | `/api/apps/{app_id}/agents-md` | `{content}` → `{status:"ok"}` (atomic UTF-8 save) |
| GET | `/api/apps/{app_id}/art-bible` | — → `{content, exists}` (reads `design/art-bible.md`) |
| PUT | `/api/apps/{app_id}/art-bible` | `{content}` → `{ok:true}` |
| POST | `/api/apps/{app_id}/enhance` | `{type}` where `type` ∈ `gdd` · `claude-md` · `agents-md` · `art-bible` |
| GET | `/api/apps/{app_id}/enhance/status` | progress of the running enhancement |

### Directives
`POST /api/deathpin/directive` `{message, priority, target_app}` leaves a note for an outside manager agent; `GET /api/deathpin/directives` lists them.

### Studio
`POST /api/studio/brainstorm` and `POST /api/apps/{app_id}/studio/{action}` with `action` ∈ `design-review` · `code-review` · `balance-check` · `consistency-check` · `tech-debt` · `asset-audit` · `content-audit` · `scope-check` · `perf-profile` · `art-bible` · `asset-spec`. `GET /api/studio/knowledge[/{key}]` reads the knowledge files in `server/config/studio/`.

### Ideas
| Method | Path | Params |
|--------|------|--------|
| GET | `/api/ideas` | `?app_id=int` |
| DELETE | `/api/ideas/{idea_id}` | `?app_id=int` (idea numbers repeat between apps; without it a number used by several apps is refused) |

### Logs
| Method | Path | Params |
|--------|------|--------|
| GET | `/api/logs` | `?app_id=int&limit=50` |

### Queue
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/queue` | everything that needs the machine for itself: running ticket, waiting tickets, operation progress. `comfy_pending` and a ticket's `job` stay empty; older app versions read them |
| GET | `/api/gpu/queue` | the lane alone (running, waiting, recent) |
| POST | `/api/queue/cancel` | cancel a waiting or running item; `build:<app_id>` goes to the build engine |

### Delivery rules (optional, needs `settings.json` → `delivery`)
For apps whose pictures come from your own Cloudflare worker: which tagged pictures each app may show. Admin only. `pool` = `jigsaw` (default) · `cards` · `events`. Details: `design/delivery_normalizer.md`.

| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/delivery/overview`, `/api/delivery/values`, `/api/delivery/preview`, `/api/delivery/catalog`, `/api/delivery/preset` | `?pool=` |
| GET / PUT | `/api/delivery/rules` | `?pool=` |
| GET / PUT | `/api/delivery/block` | `?pool=` — manual block list `{global, apps}` |
| POST | `/api/delivery/reindex` | read the tags again |
| GET | `/api/normalize/pools`, `/api/normalize/status`, `/api/normalize/report` | picture tagging with the local Ollama model |
| POST | `/api/normalize/run` | `{pool, dry_run, limit, force}` → `{op}` |
| POST | `/api/normalize/cancel` | `?op_id=` |

### R2 buckets (optional, needs `settings.json` → `r2`)

The buckets themselves — browse, headers, guarded delete, server-side copy, diffs. Registry
(bucket → files domain, role, legacy twin and the key mapping) in `server/config/r2_buckets.json`;
logic in `server/core/r2_control.py`; credentials path from `settings.json` → `r2.credentials_file`.
Design note: `design/r2_kontrol.md`.

| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/r2/buckets` | `?refresh=bool&bucket=str` — registry + object count / total bytes (cached on disk) |
| GET | `/api/r2/list` | `?bucket&prefix&cursor&limit` — folder-style browse; each object carries a `preview` flag |
| GET | `/api/r2/head` | `?bucket&key` — headers + cache-standard verdict + twin key |
| GET | `/api/r2/thumb` | `?bucket&key&size` — small JPEG; 415 + typed "no preview" for video / animated WebP / >2 MB |
| POST | `/api/r2/delete-plan` | `{bucket, keys[]}` — which keys go in which bucket, before anything is deleted |
| POST | `/api/r2/delete` | `{bucket, keys[], takedown, confirm}` — `confirm` must equal the bucket name; max 500 keys; `takedown` also clears the legacy twin; appends to `server/data/r2_audit.log` |
| POST | `/api/r2/copy` | `{src_bucket, dst_bucket, src_key\|src_prefix, dst_key\|dst_prefix}` → `{op}` (runs inside Cloudflare) |
| POST | `/api/r2/fix-headers` | `{bucket, prefix}` → `{op}` — rewrites Cache-Control that drifted from the standard, keeping Content-Type |
| GET | `/api/r2/diff` | `?rating=hot\|kid&collection=` — local "Pushed" folder vs the bucket |
| GET | `/api/r2/twin-diff` | `?bucket=` — new bucket vs its legacy twin (retirement checklist) |
| GET | `/api/r2/audit` | `?limit=` — tail of the audit log |
| GET | `/api/r2/ops`, `/api/r2/op/{op_id}` | background operations (`{id, kind, status, done, total, ok, failed, message}`) |
| POST | `/api/r2/op/{op_id}/cancel` | cancel a running operation |

The server never deletes "by prefix": the client lists, the user selects, keys are sent. A thumb
may download an image once but never a video, an animated WebP or anything over 2 MB — clients
request previews lazily and only for rows the server flagged `preview: true`.

### Server Control
| Method | Path | Effect |
|--------|------|--------|
| POST | `/api/reset` | Stop all automations and restart server |

---

## Status values

| Domain | Values |
|--------|--------|
| Tasks | `pending` · `in_progress` · `partial` · `completed` · `built` · `divided` · `failed` · `archived` |
| Apps | `idle` · `building` · `fixing` |
| Engines (`app_type`) | `flutter` · `godot` · `unity` · `phaser` · `react_native` · `python` · `custom` |
| Builds | `running` · `failed` · `success` |
| Deploy tracks | `internal` · `alpha` · `beta` · `production` |
