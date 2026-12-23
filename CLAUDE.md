# Auto Game Builder: working instructions

Auto Game Builder (AGB) is a self-hosted tool that manages, builds and ships game projects. A FastAPI server (`server/`) does all the work; a Flutter app (`app/`) is its remote control. It is live on Google Play, open source, and **used by other people**: their servers, settings files and older app versions must keep working.

**Read `gdd.md` (what the product is) and `design/art-bible.md` (how it looks) in full before changing anything.** Endpoints: `docs/api.md`.

## Hard rules

1. **Never stop or restart a running server, and never kill processes by name.** It may be building or uploading. Finish and test the change, then say that a restart is needed.
2. **Never commit, push, build or upload by hand.** The server does it (`POST /api/apps/{id}/deploy`); the release commit contains every pending change, so leave nothing half done in the folder. Agents never release to production. (Contributors without an AGB server use a normal pull request.)
3. **This repository is public.** No keys, tokens, e-mail addresses, machine paths or private project names in code, tests, documents or logs. Secrets live in git-ignored files. Never print `server/config/settings.json`.
4. **Never delete user data:** settings, database, task lists, archives, logs, build outputs, pictures.
5. **Stay compatible.** An older app must work with a newer server and the reverse. Do not rename or drop a response field an older app reads; unknown or old keys in `settings.json` must still load.
6. **"Nobody here uses it" does not make code dead.** Windows, Linux, iOS, every engine and every AI agent are features. Dead means that nothing in the product can reach it.
7. **Fail loudly.** No swallowed errors, no invented default for a missing value. A task that cannot be finished is `failed` with the reason.
8. **No placeholders:** no fake art, no TODO, no half feature.
9. The app holds no business logic and no truth of its own: the server decides, the app shows and re-fetches.

Ask the user only about money, removing a feature, breaking old data, a production release, deleting data and credentials.

## Folders

| Path | What |
|---|---|
| `server/main.py` | entry point: keys, tunnel, watchdog, log file |
| `server/api/server.py` | all routes; keep them thin, logic goes to `server/core/` |
| `server/core/deploy_engine.py` | build, version, upload, release commit |
| `server/core/apple_manager.py`, `play_http.py`, `play_levelling.py`, `store_status.py` | the stores |
| `server/core/release_gate.py` | checks before production |
| `server/core/autofix_engine.py`, `ai_tools.py`, `local_agent.py`, `agent_docs.py` | AI agent runs |
| `server/core/gpu_lane.py`, `background_ops.py`, `queue_view.py` | one heavy job at a time, long operations |
| `server/core/access.py`, `users.py` | who may call what |
| `server/database/` | SQLite; every schema change is a new step in `migrations.py` |
| `server/config/` | `settings_loader.py`, `constants.py`, `studio/` knowledge files; `settings.example.json` shows every setting |
| `app/lib/services/api_service.dart` | all HTTP calls of the app |
| `app/lib/services/demo/` | demo mode: the same answers without a server |
| `app/lib/l10n/` | texts, 20 languages |
| `app/lib/theme.dart`, `app/lib/theme/palette.dart` | colours and shapes |
| `worker/`, `workers/` | Cloudflare workers: phone proxy, player reports, purchase check |
| `tools/` | optional helper scripts, see `tools/CLAUDE.md` |

## Checks

```bash
.venv/bin/pip install -r server/requirements-dev.txt          # once
.venv/bin/python -m unittest discover -s server/tests         # from the root
cd app && flutter analyze && flutter test --no-pub --concurrency=1
```

All tests pass and analyze shows no errors before a task is done. Add a test for every fix. No emulator or phone run unless the user asks. Tests never touch the live server, its database or a store.

## Server rules

- Settings only through `config.settings_loader.get_settings()`; no path or address in code.
- `encoding="utf-8"` on every file; write through a temporary file and `os.replace`.
- `logging`, never `print()`; no key or personal data in a log line or an address.
- Input that reaches a file path or a command is checked first; commands are argument lists, not shell strings.
- Anything over 30 seconds runs in the background and returns an id (`background_ops`). Never block the event loop.
- A route that is not in the member list of `core/access.py` is admin only. Decide this for each new route.
- New or changed route: request model, thin route, test, then `docs/api.md`.

## App rules

- Check the route and its answer in `server/api/server.py` first; if it is missing, build the server side first. Then add the same call to demo mode.
- Every visible text goes into **all 20** files `app/lib/l10n/app_*.arb`, then run `flutter gen-l10n` in `app/`. `l10n_keys_test` finds a missing, untranslated or broken text. Arabic runs right to left.
- Long texts must fit at 360 dp width (`l10n_layout_test`); long content scrolls.
- Nothing to read or tap under the status or navigation bar. Touch targets are at least 48 dp.
- Messages use `AppToast`, never a SnackBar.
- State: `Provider` plus the existing services; no second library.
- Prices come from the store at runtime, never from code.

## Traps

- `pubspec.yaml` is in `app/`, not in the root.
- `tasklist.json` is locked and written by the server; change tasks through the API.
- The version number is raised by the deploy engine; do not edit it.
- A build owns its project until its worker has ended, also after a cancel. Do not clear its cancel flag from outside.
- Stopping a run must end only that run's own process tree. Never match processes by path or name: the server itself matches too.
- Cached app data has a schema version in `cache_service.dart`; raise it when a model's JSON changes.
- Many server tests load single functions with `extract()`; a new name used in such a function must be given to the test too.
- `gdd.md` and `GDD.md` are one file on some disks. Use `gdd.md`.

## Finish

When you change the product, update `gdd.md` and `design/art-bible.md` in the same task. `AGENTS.md` is an exact copy of `CLAUDE.md`: change both.
