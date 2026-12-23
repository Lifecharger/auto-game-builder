```markdown
# Auto Game Builder — Claude Code Instructions

> **Platform summary**: Open-source, self-hosted game project management platform.
> FastAPI backend orchestrates AI agents, builds, and deployments. Flutter mobile app
> is a remote-control UI only — no business logic lives in the app.

---

## Table of Contents

1. [Architecture Overview](#1-architecture-overview)
2. [Backend Server Reference](#2-backend-server-reference)
3. [API Endpoints](#3-api-endpoints)
4. [Status Values & Enums](#4-status-values--enums)
5. [Key Files](#5-key-files)
6. [Configuration & Paths](#6-configuration--paths)
7. [Game Studio Standards](#7-game-studio-standards)
8. [Flutter Conventions](#8-flutter-conventions)
9. [Python / Backend Conventions](#9-python--backend-conventions)
10. [Asset Pipeline Rules](#10-asset-pipeline-rules)
11. [Testing Protocol](#11-testing-protocol)
12. [Task Completion Checklist](#12-task-completion-checklist)
13. [Security Rules](#13-security-rules)
14. [Error Handling Policy](#14-error-handling-policy)
15. [Critical: No Fallback Policy](#15-critical-no-fallback-policy)

---

## 1. Architecture Overview

```
Mobile App (Flutter)
    └── Remote-control UI only. No business logic. No local data store.
          │
          ▼  HTTPS via Cloudflare Worker proxy
Backend Server (FastAPI, port 8000)
    ├── server/api/server.py         — all API routes
    ├── server/config/settings.json  — user-specific config (gitignored)
    ├── server/config/mcp_servers.json — MCP + API keys (gitignored)
    └── Tunnel URL → Cloudflare KV
```

**Data flow rule**: Data flows DOWN (server → app). Events flow UP (app → server via HTTP).
No circular dependencies. The app never holds authoritative state — always re-fetch from server.

**Before touching any mobile API call**:
1. Open `server/api/server.py` and confirm the endpoint exists.
2. Confirm the request/response shape matches exactly.
3. If the endpoint is missing, implement it server-side first, then wire the mobile side.

---

## 2. Backend Server Reference

- **Runtime**: FastAPI (Python), port `8000`
- **Proxy**: Cloudflare Worker — tunnel URL stored in Cloudflare KV
- **Config key**: `server/config/settings.json` → `cloudflare`
- **Restart**: `POST /api/reset` — stops all automations and restarts cleanly

---

## 3. API Endpoints

### Health & Dashboard
| Method | Path | Body / Params | Response |
|--------|------|---------------|----------|
| GET | `/` | — | `{name, version, status}` |
| GET | `/api/health` | — | `{status:"ok", time:ISO}` |
| GET | `/api/dashboard` | — | Full stats for all apps |
| GET | `/api/sync` | `?since=ISO_TIMESTAMP` | `{apps, issues, builds, sessions, deleted, server_time}` — omit `since` for full initial sync |

### Apps (CRUD)
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/apps` | `?include_archived=bool` |
| GET | `/api/apps/{app_id}` | — (app dicts include `last_build_status`, `last_upload_track` (`internal`·`alpha`·`beta`·`production`, `''` = never uploaded), `last_upload_at` and `task_status{total,pending,in_progress,completed,built,divided,failed,urgent,blocked}`) |
| POST | `/api/apps` | `{name, app_type, fix_strategy}` |
| PATCH | `/api/apps/{app_id}` | `{notes, status, publish_status, fix_strategy, package_name, project_path, app_type, github_url, play_store_url, website_url, console_url, apple_app_id, app_store_url}` |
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
| POST | `/api/apps/{app_id}/tasks/archive` | — (force-archive, keeps last 100; the server also sweeps every app every 6 h) |
| POST | `/api/apps/{app_id}/tasks/{task_id}/run` | — (run AI on task) |

### Builds & Deploy
| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/builds` | `?app_id=int&limit=20` |
| GET | `/api/builds/{build_id}` | — |
| GET | `/api/apps/{app_id}/build-targets` | — |
| POST | `/api/apps/{app_id}/deploy` | `{track, build_target, upload}` |
| POST | `/api/apps/{app_id}/deploy/cancel` | — |
| POST | `/api/apps/{app_id}/deploy/retry-upload` | — (retry AAB upload, no rebuild; 404 = no such app or no finished bundle, 409 = a build or upload is running) |
| GET | `/api/apps/{app_id}/deploy/status` | — |

**Multi-Platform & Dual Deploy (Android & iOS)**:
- `build_target` options for Flutter: `apk`, `aab`, `exe`, `web`, `ios`, and `dual` (Dual AAB + iOS).
- In `dual` mode, AGB builds Android AAB (+ Google Play upload if enabled) and then iOS IPA (+ App Store Connect upload if enabled) sequentially to prevent Gradle/Xcode lock collisions.
- Unified tracks map across both platforms: `internal` (Play Internal & TestFlight Internal), `alpha`/`beta` (Play Closed/Open & TestFlight External), and `production` (Google Play Production & Apple App Store).
- **Lower Play tracks follow** (`server/core/play_levelling.py`, owner 2026-12-12: "if an app has 1.06 in production, all previous channels should be at least 1.06"): when a deploy upload, a retry-upload or a promote writes a release to a Play track, every LOWER track (internal < alpha and custom closed tracks < beta < production) whose highest versionCode is below the new one gets the same versionCodes in the same edit, before the commit (status `completed`, target's name and release notes; `draft` when the target is a draft). Never a downgrade, never a higher or same-level track; tracks with no release and tracks whose releases are all `halted` are skipped; form-factor tracks (`wear:`...) are never touched. If Play refuses the commit, the lower tracks are put back and the release is committed on its own. The deploy message names them: `Deployed to alpha: v1.0.17+23 (internal levelled to 23)`; promotes record a `level` row in `store_promotions`. Switch: `settings.json` `deploy.level_lower_tracks` (default `true`, read live).
- Apple App Store Connect API integration is encapsulated in `server/core/apple_manager.py` (JWT auth with `AuthKey_*.p8`, automated bundle ID registration, fastlane sigh profile generation, and xcrun altool uploads). All credentials remain gitignored in `settings.json["apple"]` and the local keys folder.

### Store status & promote without rebuild
What Google Play and App Store Connect hold per app is read and remembered in the `store_status` table (`server/core/store_status.py`): Play tracks (production, beta, alpha, internal) with versionCode / versionName / release status, TestFlight builds (version, build, processing and beta state) and App Store versions (state, attached build). Refreshed after every finished upload (Play after 30 s, Apple after 20 min), by a background sweep of stores older than 6 h (checked every 15 min, 2 s between apps), and on demand. A failed refresh keeps the last data next to its `error`. App dicts carry it as `store_status: {play, apple}`; each store has `display` = the highest version found, labelled with its track (same version on several tracks: production > beta > alpha > internal on Play, live > review > testflight on Apple), plus the full `entries` list. Every promote / attach / submit is recorded in `store_promotions` (who, when, from, to, version) and logged.

| Method | Path | Body / Params |
|--------|------|---------------|
| GET | `/api/apps/{app_id}/store-status` | — → `{app_id, play, apple}` (remembered data, no store call) |
| POST | `/api/apps/{app_id}/store-status/refresh` | — refresh now (forced) → `{app_id, play, apple}` |
| POST | `/api/store-status/refresh` | — pull-to-refresh: the caller's apps in the background; apps read in the last 5 min are skipped → `{queued}` |
| POST | `/api/apps/{app_id}/promote` | `{store:"play", from, to, rollout?}` copies the live release of `from` to `to` through an edit (no rebuild; `rollout` 0..1 = staged). `{store:"apple", build_id?}` attaches the highest valid TestFlight build (or `build_id`) to the editable App Store version, creating it when missing; never submits → `{ok, result, store_status}` |
| POST | `/api/apps/{app_id}/submit-for-review` | `{confirm: true}` (required) — Apple only, the owner's explicit action → `{ok, result, store_status}` |
| GET | `/api/apps/{app_id}/promotions` | `?limit=50` — promote history |

Errors: 400 = the request cannot work (no live release on the source track, no processed build, ...); 502 = Google / Apple refused, with their message. Members may use these on their own apps.

The phone app also has a demo mode ("Try demo" before pairing): `app/lib/services/demo/` answers every request in memory with sample data (no network); actions are simulated.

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

### Ideas
| Method | Path | Params |
|--------|------|--------|
| GET | `/api/ideas` | `?app_id=int` |
| DELETE | `/api/ideas/{idea_id}` | `?app_id=int` (idea numbers repeat between apps; without it a number used by several apps is refused) |

### Logs
| Method | Path | Params |
|--------|------|--------|
| GET | `/api/logs` | `?app_id=int&limit=50` |

### Asset Pipeline

Delivery endpoints `/api/delivery/overview`, `/rules`, `/values`, and `/preview` accept
`pool=jigsaw|cards` (default jigsaw). Rules PUT uses the same query parameter. Card
metadata is created during push, not through the Jigsaw EXIF reindex endpoint.

### R2 buckets ("Kovalar", task #381)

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
| GET | `/api/r2/ops`, `/api/r2/op/{op_id}` | background operations (same body as the flow ops) |
| POST | `/api/r2/op/{op_id}/cancel` | cancel a running operation |

The server never deletes "by prefix": the client lists, the user selects, keys are sent. A thumb
may download an image once but never a video, an animated WebP or anything over 2 MB — clients
request previews lazily and only for rows the server flagged `preview: true`.

Jigsaw flow additions from the same task: `POST /api/jigsaw/flow/match` (pair orphan videos with
their images by first-frame similarity), `GET /api/jigsaw/flow/bundle` (every file a reject would
delete, extras included), `GET /api/jigsaw/flow/webp` (how many videos still lack a WebP twin) and
`keep_names` on `POST /api/jigsaw/flow/accept` (keep the original file name instead of renumbering).

```
GET  /api/pipeline/scan
POST /api/pipeline/sessions              {source_folder, rating}
GET  /api/pipeline/sessions
GET  /api/pipeline/assets                ?session_id,status,rating,collection,offset,limit
GET  /api/pipeline/assets/{id}
GET  /api/pipeline/assets/{id}/thumbnail
GET  /api/pipeline/assets/{id}/image
POST /api/pipeline/match
POST /api/pipeline/tag
POST /api/pipeline/accept
POST /api/pipeline/reject
POST /api/pipeline/generate-music
POST /api/pipeline/push
GET  /api/pipeline/collections
POST /api/pipeline/collections
GET  /api/pipeline/ops/{op_id}
POST /api/pipeline/ops/{op_id}/cancel
POST /api/pipeline/grok/run
POST /api/pipeline/grok/seed
GET  /api/pipeline/grok/status
GET  /api/pipeline/grok/catalog
GET  /api/pipeline/grok/catalog/collections
POST /api/pipeline/catalog/import
```

### Server Control
| Method | Path | Effect |
|--------|------|--------|
| POST | `/api/reset` | Stop all automations and restart server |

---

## 4. Status Values & Enums

| Domain | Values |
|--------|--------|
| Tasks | `pending` · `in_progress` · `completed` · `built` · `failed` |
| Apps | `idle` · `building` · `fixing` |
| Engines (`app_type`) | `flutter` · `godot` · `unity` · `phaser` · `react_native` · `python` · `custom` |
| Builds | `running` · `failed` · `success` |
| Deploy tracks | `internal` · `alpha` · `beta` · `production` |

---

## 5. Key Files

| File | Purpose |
|------|---------|
| `server/api/server.py` | All FastAPI routes — source of truth for the API |
| `server/config/settings.json` | User-specific runtime config (gitignored) |
| `server/config/mcp_servers.json` | MCP server configs + API keys (gitignored) |
| `server/config/settings_loader.py` | Loads settings; auto-detects tools on PATH |
| `app/lib/services/api_service.dart` | All HTTP calls from the mobile app |
| `app/lib/config.dart` | Mobile app configuration constants |
| `app/pubspec.yaml` | Flutter dependencies (NOT at repo root) |

---

## 6. Configuration & Paths

All tool paths and directories come from `server/config/settings.json`. **Never hardcode paths.**

```python
from config.settings_loader import get_settings

s = get_settings()
flutter  = s.get("flutter_path", "flutter")
godot    = s.get("godot_path",   "godot")
unity    = s.get("unity_path",   "Unity")
projects = s.get("projects_root", "~/Projects")
keys     = s.get("keys_dir", "")
tools    = s.get("tools_dir", "")
```

`settings_loader` will auto-detect tools on `PATH` if not explicitly configured.
Never use `os.path.expanduser("~/…")` directly for project paths — always go through settings.

### settings.json Structure Reference

```json
{
  "cloudflare":  { ... },
  "engines":     { "flutter_path": "...", "godot_path": "...", "unity_path": "..." },
  "paths":       { "keys_dir": "...", "tools_dir": "...", "projects_root": "..." }
}
```

---

## 7. Game Studio Standards

These rules apply to every game and app built or managed by this system.

### 7.1 Player Experience First

Think like a player, not a developer.

- Every UI decision must answer: *"Does this feel good to play?"*
- Latency, responsiveness, and visual clarity take priority over code elegance.
- If a feature works technically but feels bad, it is not done.
- Frame rate stability > visual fidelity when there is a conflict.
- Default to portrait mode. Landscape requires explicit justification.

### 7.2 Feedback on Every Action

Every meaningful player action must produce **all three**:

1. **Visual feedback** — animation, color change, particle, shake, flash, etc.
2. **Audio feedback** — sound effect matched to the action's weight.
3. **State change** — the game world must visibly reflect the result.

Silent, invisible actions are bugs. "It works in code" is not enough.

### 7.3 Data-Driven Values

Economy, balance, and tuning values must come from config files — never from code literals.

- XP amounts, costs, cooldowns, damage values, spawn rates → config file.
- In Flutter, load from server or local JSON; never `const int goldReward = 50;`.
- In Godot/game engine scripts, load from a `GameConfig` resource or exported variable.
- Config files live in the app's project directory; path resolved via `settings.json`.
- If a config value is missing, **fail loudly** — do not silently substitute a magic number.

### 7.4 Single Responsibility

One script / widget / module = one system.

- A `PlayerController` handles movement. It does not also manage inventory or UI.
- A Flutter widget renders UI. It does not contain API calls or game logic.
- If a file needs to import more than ~3 unrelated systems, split it.
- Utility files are acceptable only when shared by 3+ callers.

### 7.5 Architecture: Data Down, Events Up

- **Data flows down**: parent passes data to children via constructors / props.
- **Events flow up**: children notify parents via callbacks / event buses — never direct parent references.
- **No circular dependencies**: A → B → A is always a design error; restructure.
- In Flutter: use `Provider` / `Riverpod` / `BLoC` for cross-widget state. Do not pass deeply nested callbacks.
- In Godot: signals flow up; exported variables / `autoload` singletons flow down.

### 7.6 Asset Quality — No Placeholders

- **NEVER** use placeholder art, colored rectangles, missing-texture defaults, or TODO image slots.
- If a visual asset is needed → generate it with PixelLab MCP or a Python script under the appropriate vendor subfolder in `tools/` (`tools/pixellab/`, `tools/grok/`, `tools/meshy/`, `tools/tripo/`). See `tools/CLAUDE.md` for the full per-tool reference.
- If generation fails (no credits, API error) → mark the task **failed** with the reason. Do not ship a placeholder.
- Animations must be real multi-frame animations. Static-sprite "animation" = task failed.
- Audio assets must be real sound files. Silence is not a sound effect.

---

## 8. Flutter Conventions

### Project Layout
- `pubspec.yaml` is in `app/`, not the repo root. Always `cd app/` before Flutter commands.
- Flutter binary path: `settings.json` → `engines.flutter_path` (fallback: `flutter` on PATH).

### After Every Code Change
```bash
flutter analyze          # must produce zero errors
flutter test             # run if tests exist for the changed area
```
Never submit a task as complete if `flutter analyze` has errors.

### Mobile UI Rules
- **Touch targets**: minimum 48 × 48 dp for all interactive elements.
- **Bottom navigation**: every app/game must have a `BottomNavigationBar` (or `NavigationBar`). Never rely solely on back buttons or drawer menus.
- **System navigation bar**: always wrap root scaffold with `SafeArea`, or apply `MediaQuery.of(context).padding.bottom` to avoid content hidden under the Android gesture bar.
- **Responsive layouts**: use `LayoutBuilder` / `MediaQuery` for breakpoints. Test at 360 dp width minimum.
- **Portrait-first**: default orientation is portrait. Landscape must be explicitly requested.

### Pricing & IAP
- Prices ALWAYS come from the platform at runtime (Google Play Billing / App Store).
- If price is not yet loaded, show a `CircularProgressIndicator` — **never** a hardcoded string like `"$0.99"`.
- Test ads (`ca-app-pub-3940256099942544/…`) during development; production ad unit IDs only in release builds.

### State Management
- Use the state management solution already present in the project (check `pubspec.yaml`).
- Do not introduce a second state management library.
- Ephemeral widget state → `setState`. Cross-widget / persistent state → existing solution.

### Signing
- Signing key directory: `settings.json` → `paths.keys_dir`.
- Never commit keystore files or `key.properties` to git.

---

## 9. Python / Backend Conventions

### File Encoding
Always specify `encoding="utf-8"` when opening files. Windows defaults to the locale encoding (e.g., `cp1254` for Turkish) which silently corrupts non-ASCII characters.

```python
# Correct
with open(path, "r", encoding="utf-8") as f:
    data = f.read()

# Wrong — omitting encoding
with open(path, "r") as f:
    data = f.read()
```

### Settings Access
Never import `settings.json` directly. Always use:

```python
from config.settings_loader import get_settings
s = get_settings()
```

### Adding New Endpoints
1. Define the Pydantic request/response models first.
2. Add the route to `server/api/server.py`.
3. Keep business logic in helper functions/modules — routes stay thin.
4. Return consistent error shapes: `{"detail": "human-readable message"}` with appropriate HTTP status codes.
5. Update `CLAUDE.md` Section 3 with the new endpoint.

### Logging
- Use Python's `logging` module — never raw `print()` for server-side diagnostics.
- Log level conventions: `DEBUG` = developer detail, `INFO` = normal operations, `WARNING` = degraded but continuing, `ERROR` = operation failed, `CRITICAL` = server cannot continue.
- Include `app_id` and `task_id` in log messages where applicable for traceability.

### Long-running Operations
- Any operation expected to exceed 30 s must be async and return an operation ID.
- The client polls `GET /api/pipeline/ops/{op_id}` for status.
- Never block the FastAPI event loop with synchronous subprocess calls — use `asyncio.create_subprocess_exec`.

---

## 10. Asset Pipeline Rules

The asset pipeline (`/api/pipeline/…`) manages generated and imported game assets.

- **Scan before push**: always `GET /api/pipeline/scan` to verify source assets before starting a session.
- **Operation tracking**: long-running pipeline ops return an `op_id`. Poll `/api/pipeline/ops/{op_id}` until `status` is `completed` or `failed`.
- **Collections**: assets must be assigned to a collection before push. Uncollected assets are not shippable.
- **Music generation**: `POST /api/pipeline/generate-music` is async; treat it like any other long-running op.
- **Grok catalog**: import via `POST /api/pipeline/catalog/import` after confirming catalog state with `GET /api/pipeline/grok/catalog`.

---

## 11. Testing Protocol

### When a Test Task Is Assigned
1. Request builds through the AGB pipeline and its GPU lane. Default to AAB on the internal channel with upload enabled (`track: internal`, `build_target: aab`, `upload: true`); use APK only when the user explicitly requests it.
2. Use an emulator or launch a GUI only when the user explicitly requests it. The user normally tests on a real phone.
3. Run the relevant automated tests; distinguish automated results from device checks.
4. For each problem found: create a **separate new task** in `tasklist.json` with a clear title and reproduction steps.
5. If everything passes: report **"All tests passed"** — do not create tasks.

### Emulator Exclusions (real device only)
Do not test or report failures for these on an emulator:
- Dynamic price loading
- Google Play Billing / IAP
- Google Sign-In
- Cloud save / remote config
- Push notifications

### Analyze Before Submitting
```bash
flutter analyze    # zero errors required
```
A task is not complete if analysis fails.

---

### Regression suite and runtime rules (task #365)
- Backend: `python -m unittest discover -s server/tests -v` from the project root. Tests isolate functions and never import the live Comfy dispatcher or write live job state.
- Mobile: `flutter test --no-pub --concurrency=1` from `app/`. Run analysis with zero errors; record existing informational lints separately.
- Every build uses the AGB pipeline / `gpu_lane`; agents must not start direct Flutter, Godot, Unity or Gradle builds.
- Preserve dispatcher-owned lane tickets during reorder. Do not release a cancelled Comfy job's lane until its prompt ID is absent from ComfyUI's queue.
- Keep build cancellation set until the worker exits. New attempts may not overlap a cancelled attempt's cleanup.
- `/api/queue` waiting tickets expose `can_move_up` and `can_move_down`; `build:<app_id>` job IDs route cancellation to the build engine.
- `/api/sync` replay cursors precede snapshot reads; delta timestamps intentionally overlap their second.
- Generated audio is a distinct media type, not an image source. See `gdd.md` for the current queue/media contracts.
- Maintain `AGENTS.md` as an exact copy of this project's `CLAUDE.md`.

## 12. Task Completion Checklist

Before marking any task `completed`, verify:

- [ ] Feature works end-to-end (server + mobile) as described.
- [ ] `flutter analyze` returns zero errors.
- [ ] No hardcoded prices, paths, or magic numbers introduced.
- [ ] All new visual elements have real assets — no placeholders.
- [ ] All player actions have visual + audio + state feedback.
- [ ] New API endpoints are documented in Section 3 of this file.
- [ ] New config values are loaded from `settings.json`, not hardcoded.
- [ ] File encoding is `utf-8` for all new Python file I/O.
- [ ] No `print()` statements left in server code.
- [ ] No `TODO` comments left in shipped code.

---

## 13. Security Rules

AGB is a public repository. The release pipeline automatically commits and pushes: inspect pending changes before building, and keep secrets and machine-specific paths out of source, logs and commits.

- **API keys** live in `server/config/mcp_servers.json` (gitignored). Never hardcode them.
- **Signing keystores** live in the directory specified by `paths.keys_dir`. Never commit them.
- **Never log secrets**: API keys, tokens, and passwords must not appear in log output.
- **Input validation**: all user-supplied values that reach the filesystem or a subprocess must be sanitized. No shell injection.
- **Cloudflare tunnel**: the tunnel URL is fetched from Cloudflare KV at runtime; never cache it to disk in a way that could be stale after a tunnel restart.
- **No `--no-verify`**: never skip git hooks. Fix the underlying issue instead.

---

## 14. Error Handling Policy

- **Fail loudly at boundaries**: validate at system edges (user input, external APIs, file I/O). Trust internal code contracts.
- **No silent swallowing**: a bare `except: pass` or `catch (_) {}` that hides an error is a bug, not error handling.
- **Propagate with context**: when re-raising, add context. `raise RuntimeError(f"Failed to load asset {path}") from e`
- **No fallback magic numbers**: if a config value is missing, raise — do not substitute a default that silently alters game balance.
- **Task failure is honest**: if a task cannot be completed correctly, set status to `failed` with a clear reason. A broken "completed" task is worse than an honest failure.

---

## 15. Critical: No Fallback Policy

These rules override any instinct toward "just get something on screen":

| Situation | Wrong | Right |
|-----------|-------|-------|
| Asset missing | Show colored rectangle | Generate it or mark task `failed` |
| Asset generation fails | Show default icon | Mark task `failed` with reason |
| Animation fails | Ship static sprite | Mark task `failed` |
| Feature half-done | Leave TODO comment | Complete it or mark task `failed` |
| Config value missing | Use magic number fallback | Raise and surface the error |
| Error caught silently | `except: pass` | Log + propagate or handle explicitly |

**"Fallback exists" is not a definition of done.**
**A try-catch that swallows exceptions is hiding a problem, not solving it.**
```
