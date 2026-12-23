<div align="center">

<img src="app/store_icon_1024.png" alt="Auto Game Builder" width="120" />

# Auto Game Builder

**Your own game studio pipeline — build, ship and fix games from your phone.**

Self-hosted · Android + iOS · Google Play + App Store · AI agents that work through your task list

[![Google Play](https://img.shields.io/badge/Google%20Play-Download-green?logo=google-play)](https://play.google.com/store/apps/details?id=com.lifecharger.appmanager)
[![App Store](https://img.shields.io/badge/App%20Store-Download-blue?logo=apple)](https://apps.apple.com/app/id6837971466)
![Server](https://img.shields.io/badge/server-macOS%20%7C%20Windows%20%7C%20Linux-blue)
![Engines](https://img.shields.io/badge/engines-Flutter%20%7C%20Godot%20%7C%20Unity%20%7C%20Phaser-purple)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

<img src="docs/screenshots/welcome.png" alt="Welcome screen with Try demo" width="260" />&nbsp;&nbsp;&nbsp;<img src="docs/screenshots/dashboard.png" alt="Dashboard with Google Play and App Store channels per game" width="260" />

<sub>Left: try the app without a server. Right: every game with its Play tracks and App Store state (demo data).</sub>

</div>

---

## Why

Shipping a game is mostly not making the game: it is version bumps, signing, uploads, store tracks, review submissions, and a long list of small fixes. Auto Game Builder runs that whole loop on your own machine and puts it in your pocket:

| | |
|---|---|
| 🚀 **One tap, both stores** | Build Android and iOS together, upload to Google Play and TestFlight, then promote or send to App Review from the phone |
| 👀 **See every channel** | Each game card lists every active Play track and its App Store state — live, in review, TestFlight, or not released yet |
| 🤖 **AI that works the backlog** | Claude Code (or Gemini, Codex, a local model) picks up tasks, fixes bugs, runs the tests, and reports back |
| 🍎 **Mac-native** | Run the server on a Mac for iOS builds, App Store Connect uploads and an always-on background service |
| 🔒 **Yours** | Self-hosted, API-key + HMAC protected, multi-user, open source (GPL-3.0) |
| 🎮 **Try first** | Open the app and tap **Try demo** — the whole app runs offline on sample data |

**Jump to:** [My games](#see-my-games) · [Features](#features) · [Security](#security) · [Architecture](#architecture) · [Quick Start](#quick-start) · [Prerequisites](#prerequisites) · [API](#api-reference) · [Roadmap](#roadmap)

## See My Games

Every game on **[Lifecharger on Google Play](https://play.google.com/store/apps/developer?id=Lifecharger)** is built, shipped and maintained with Auto Game Builder.

## Features

### Multi-Agent AI
- **Claude Code**, **Gemini CLI**, **Codex CLI**, and **Aider** for bug fixes, feature implementation, and task automation
- **Local AI** via Aider + Ollama for offline/private work (default model: `qwen2.5-coder:7b`)
- Smart prompt templates per engine (Flutter, Godot, generic) with code quality standards baked in

### Game Studio
One-tap Studio Actions — each button creates an enriched task in your project's `tasklist.json` that the next autonomous AI run consumes. Distilled from the [Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) skill framework into a condensed, autonomous-first shape.

**Studio Reviews** (Issues screen → `🧪` popup):
- **Design Review** — GDD section audit against 8-section standard + mechanic clarity + monetization ethics
- **Code Review** — per-engine code quality, crash risks, memory leaks, architecture smells
- **Balance Check** — economy, progression curves, reward pacing, ethical monetization patterns
- **Consistency Check** — cross-document drift scanner (GDD ↔ code ↔ data files) catching conflicting stats, prices, and formulas
- **Tech Debt Scan** — Tier 1/2/3 debt triage for god scripts, duplicates, dead code, stale TODOs
- **Asset Audit** — cross-reference `assets/` against code references and GDD plans — broken refs, orphans, missing planned, placeholders
- **Content Audit** — walk every shippable surface (levels, characters, items, dialogue, UI) for completeness and dead ends
- **Scope Check** — producer reality-check with cut list and weeks-to-clear estimate
- **Performance Profile** — player-felt bottleneck analysis (frame drops, memory, load time) — no micro-optimization noise

**Art & Assets** (Issues screen → `🎨` popup):
- **Art Bible** — one-time authoring of `design/art-bible.md`, the 9-section visual identity anchor (color palette, character direction, UI language, style prohibitions) that every future asset-generation task reads as a constraint
- **Asset Specs** — per-asset spec generator — bundles the art bible + GDD entry into a ready-to-run prompt tuned for the target generator (PixelLab / Meshy / Tripo)

**Task creation**:
- **Brainstorm** — AI-generated game concepts with full GDD scaffolding (Dashboard → Brainstorm FAB)
- **Generate Ideas** — session-focused idea generation weighted by visual / gameplay / code / polish (Issues screen top bar)
- **Document Enhancement** — AI-powered improvement of `gdd.md`, `CLAUDE.md`, `AGENTS.md` and `design/art-bible.md` (App Detail screen)

**Built-in knowledge base** at `server/config/studio/*.md` — 15 condensed specialist files covering brainstorming, GDD templates, gameplay/UX, code quality, visual audit, polish, consistency scanning, tech debt, asset audit, content audit, scope, performance, art bible, asset specs. Each is ~40-60 lines, autonomous-first, and loads into task prompts automatically based on the action.

### Store Status at a Glance
Every app card shows where each build is, on both stores:
- **Google Play** — every active track (production, beta, alpha, internal) with its version; halted tracks stay hidden
- **App Store** — live, approved, in review, and the newest TestFlight build when it is ahead of them
- **"Not released yet"** when nothing is out to players on that store
- **Promote to production** (Play) appears only when a test track holds a newer build than production
- **Send to review** (Apple) attaches the newest TestFlight build to the App Store version and submits it in one tap
- Status refreshes in the background; approved Apple versions are released automatically when the app is set to

### Apple / iOS Pipeline (macOS host)
- **One-tap iOS builds** for Flutter and Godot 4 projects — Xcode archive, signing, export to IPA
- **Dual builds** — one tap builds the Android AAB and the iOS IPA, uploads both (Play track + TestFlight) and bumps the version once
- **App Store Connect API** — registers bundle ids, creates provisioning profiles, uploads the IPA, and waits for processing
- **Auto-attach** — a freshly processed build is attached to the editable App Store version (never while a version is in review)
- **Submit for review** — sends the version together with its ready in-app purchases, subscriptions and Game Center achievements/leaderboards. Note: Apple only accepts an app's *first* purchases through the App Store Connect website; AGB detects that case and tells you
- **Project fix-ups before every build** — app icon from the project's store icon, Info.plist essentials (display name, export compliance, SKAdNetwork list for AdMob), entitlements (Sign in with Apple, Game Center), Godot iOS export preset
- **Store screenshots** upload to App Store Connect

### Build & Deploy
- **One-tap builds** for Flutter, Godot, Unity and Phaser (Capacitor) projects; React Native, Python and custom projects run their own build command
- **Build targets**: AAB, APK, Debug APK, IPA (iOS), Dual (AAB + IPA), Windows, Linux, Web — per engine, see [Supported Tech Stacks](#supported-tech-stacks)
- **Google Play deployment** — automatic version bumping, AAB upload, track selection (internal/alpha/beta/production)
- **App Store deployment** — IPA upload to TestFlight, then attach and submit from the phone (see above)
- **Release commits** — each successful deploy commits the project as `Release vX+Y to <track>`
- **Python projects** supported for `python -m build` workflows
- Auto-detected build commands and output paths per engine

### Issue Tracking & Auto-Fix
- Create issues (bug, ANR, crash, improvement, feature, idea) with priority levels
- Queue issues for AI auto-fix with engine-specific prompt templates
- Session tracking with 20-minute timeout, internet-aware scheduling

### Task Automation
- Every run starts by reading the project's own documents in full (`CLAUDE.md` or `AGENTS.md`, `gdd.md`, `design/art-bible.md`), with every agent
- Continuous automation loops with configurable intervals
- One-shot and per-task execution scripts
- Background process management with auto-restart on failure

### MCP Integration
Extend AI agent capabilities with Model Context Protocol servers:
- **[PixelLab](https://github.com/pixellab-code/pixellab-mcp)** — AI pixel art generation (characters, tilesets, UI, backgrounds)
- **[ElevenLabs](https://github.com/elevenlabs/elevenlabs-mcp)** — AI audio, music, and sound effects
- **[Meshy AI](https://github.com/pasie15/meshy-ai-mcp-server)** — 3D model generation (text-to-3D, image-to-3D, rigging, animation)
- **[Mobile MCP](https://github.com/mobile-next/mobile-mcp)** — Device testing and automation
- **Godot MCP** — Godot engine tools (cloud, requires Claude Max)
- **Cloudflare MCP** — Cloudflare management (cloud, requires Claude Max)
- Per-app MCP assignment — each project gets its own set of MCP servers
- Preset auto-setup and custom server registration via API

### Multi-User
- **Admin** sees everything; **members** see and act only on the apps they own
- Each user gets their own API key (shown once, stored hashed, rotatable)
- Lets a teammate or family member build their own games on the same server

### Accounts Are Optional
- **Continue without an account** — the full app works; your server list just stays on that device
- **Sign in with Google** keeps the server list in your Google Drive; **Sign in with Apple** (iPhone/Mac) keeps it on your Apple ID — so a new phone finds your servers again
- In-app account deletion for Apple accounts

### Demo Mode
- **Try demo** on the companion app's first screen runs the whole app offline on sample data — no server, nothing sent anywhere
- Builds, promotes and review submissions are simulated in memory; leaving the demo wipes it
- Made for App Review and for anyone who wants to look before installing the server

### Remote Access
- **Cloudflare Worker** proxy for a permanent phone-to-PC URL
- **Cloudflare Tunnel** with auto-registration to KV
- Access your server from anywhere — the URL never changes even when the tunnel restarts

### AI Chat (API)
- `POST /api/chat`: conversational AI endpoint with context-aware specialist routing
- Automatically loads relevant knowledge (brainstorm, code quality, visual audit, polish, gameplay) based on the question

### Helper Scripts (optional)
Stand-alone scripts in `tools/`. The server and the app do not need them; an AI agent can call them while it works on a task:
- **`tools/pixellab/`** — pixel art: characters, tilesets, UI elements, backgrounds
- **`tools/meshy/`**, **`tools/tripo/`** — 3D models from text or images, with rigging and animation
- **`tools/blender/`** — mesh splitting and Mixamo animation import
- **`tools/media/`** — image padding, video to frames
- **ElevenLabs** (sound and music) — through its MCP server

Vendor API keys live in the gitignored `server/config/mcp_servers.json`. See `tools/CLAUDE.md` for details.

## Security

Auto Game Builder takes security seriously. Your development PC is exposed to the internet via Cloudflare tunnels, so multiple layers of protection are in place:

### How It Works

```
Phone ──X-API-Key──> Worker ──verify HMAC──> Tunnel ──validate key──> Your Server (Mac/PC)
```

| Layer | Threat | Protection |
|-------|--------|------------|
| **API Key Authentication** | Unauthorized access to your server | Every request requires a shared secret (`X-API-Key` header). Both the Cloudflare Worker and the PC server independently validate it. |
| **HMAC-Signed Tunnel URLs** | KV poisoning / man-in-the-middle | When the server writes its tunnel URL to Cloudflare KV, it also writes an HMAC-SHA256 signature. The Worker verifies this signature before proxying — a poisoned URL fails verification. |
| **QR Code Pairing** | Secure key exchange | The API key is transferred from PC to phone via QR code scan (physical/local channel). The key never travels through the internet during setup. |
| **Worker Secrets** | Key leakage | API key and HMAC secret are stored as Cloudflare Worker secrets (encrypted, never visible in dashboards or logs). |

### Pairing Your Phone

1. **Start the server** — keys are auto-generated on first run and saved to `settings.json`
2. **On the desktop app** — go to Settings > "Show Pairing QR Code"
3. **On your phone** — go to Settings > "Scan QR Code to Pair"
4. Done. Your phone is now authenticated for all future requests.

### What's Protected

- All `/api/*` endpoints require a valid API key (except `/api/health` and pairing, which needs a one-time code)
- The Worker rejects requests without a valid key before they ever reach your PC
- Tunnel URLs in KV are cryptographically signed — even with Cloudflare account access, an attacker cannot redirect traffic without the HMAC secret

## Architecture

```
auto-game-builder/
  server/              Python/FastAPI backend (runs on your dev machine; Mac recommended)
    api/server.py        REST API (apps, issues, tasks, builds, studio, chat)
    core/                Engine modules (build, deploy, autofix, AI tools)
    config/              Settings, MCP servers, studio knowledge base
    database/            SQLite with WAL mode (thread-safe, auto-migrating)
  app/                 Flutter companion app (Android, iPhone, Windows)
  worker/              Cloudflare Worker proxy (JS)
  tools/               Optional helper scripts, organized by vendor:
    apple/ (App Store Connect capabilities, Game Center, profiles)
    pixellab/ meshy/ tripo/ blender/ media/ ...
```

### Supported Tech Stacks

| Engine | Detection | Build targets | Store upload | Scaffold |
|--------|-----------|---------------|--------------|----------|
| **Flutter** | `pubspec.yaml` | AAB, APK, IPA, Dual (AAB + IPA), Windows EXE, Web | Google Play + App Store | `flutter create` |
| **Godot 4.x** | `project.godot` | AAB, APK, IPA, Dual (AAB + IPA), Windows, Linux, Web | Google Play + App Store | — |
| **Unity 6** | `ProjectSettings/ProjectVersion.txt` | AAB, APK, Debug APK | Google Play | — (see [Unity Support](#unity-support)) |
| **Phaser** (Capacitor) | `capacitor.config.ts` | AAB, APK, Debug APK, Web | Google Play | Custom template |
| **React Native**, **Python**, **Custom** | `package.json`, `pyproject.toml`, manual | — (tasks, documents and AI runs only) | — | — |

IPA and Dual builds need a macOS host with Xcode.

## Quick Start

### Server Setup
```bash
git clone https://github.com/Lifecharger/auto-game-builder.git
cd auto-game-builder
pip install -r server/requirements.txt
python setup_wizard.py
python server/main.py
```

On macOS you can start it with `./start_agb.sh` instead. To keep it running after logout and reboots, register it as a launchd user agent (`~/Library/LaunchAgents/<your-label>.plist` running `start_agb.sh` with `KeepAlive`), then restart it with `launchctl kickstart gui/$(id -u)/<your-label>`.

The setup wizard offers two modes:
1. **Agent mode** (recommended): Generates a prompt — paste it into Claude/Gemini/Codex and the AI configures everything automatically
2. **Manual mode**: Walk through each step interactively

### Mobile App
Install from [Google Play](https://play.google.com/store/apps/details?id=com.lifecharger.appmanager) (the iPhone version is on its way to the App Store) or build from source:
```bash
cd app
flutter pub get
flutter build windows --release   # Windows desktop
flutter build apk --release       # Android APK
flutter build appbundle --release  # Android AAB (Google Play)
flutter build ipa --release        # iPhone (on a Mac with Xcode)
```
No server yet? Open the app and tap **Try demo**.

## Prerequisites

### Required
- **Python 3.10+** — [python.org](https://www.python.org/downloads/)
- **At least one AI agent**:
  - [Claude Code](https://docs.anthropic.com/en/docs/claude-code) (recommended)
  - [Gemini CLI](https://github.com/google-gemini/gemini-cli)
  - [Codex CLI](https://github.com/openai/codex)
  - [Aider](https://aider.chat/) (also powers local AI mode with Ollama)

### Optional (for full functionality)
- **Flutter SDK** — [flutter.dev](https://flutter.dev/docs/get-started/install) (for building Flutter games)
- **Godot Engine** — [godotengine.org](https://godotengine.org/download) (for building Godot games)
- **Unity 6 + Android Build Support** — [unity.com/download](https://unity.com/download) (for building Unity games; install via Unity Hub)
- **Node.js** — [nodejs.org](https://nodejs.org/) (for Phaser/Capacitor builds, React Native, Mobile MCP, wrangler)
- **Ollama** — [ollama.com](https://ollama.com/) (for local/offline AI via Aider)

### For iOS builds (macOS host)
- **Xcode** (from the Mac App Store) with command-line tools, and **CocoaPods** (`brew install cocoapods`)
- An **Apple Developer Program** membership
- An **App Store Connect API key** (Users and Access → Integrations → App Store Connect API, role App Manager or Admin). Put its key id, issuer id, team id and the path to the `.p8` file under `apple` in `server/config/settings.json` — keep the file outside the repo
- A distribution signing certificate in the login keychain (AGB unlocks the keychain for head-less builds)

### Remote Access (phone outside local network)
To access your server from your phone over the internet:

1. **Install cloudflared**:
   - Windows: `winget install Cloudflare.cloudflared`
   - macOS: `brew install cloudflared`
   - Linux: [Cloudflare docs](https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/)

2. **Install and authenticate wrangler** (for Cloudflare KV — stores your tunnel URL):
   ```bash
   npm install -g wrangler
   wrangler login
   ```
   This opens a browser to authenticate with your Cloudflare account. After login, the setup wizard can auto-configure tunnel settings.

3. **Deploy the worker and set secrets** (after first server start generates keys):
   ```bash
   cd worker && npx wrangler deploy
   # Read keys from server/config/settings.json, then:
   echo "YOUR_API_KEY" | npx wrangler secret put API_KEY
   echo "YOUR_HMAC_SECRET" | npx wrangler secret put HMAC_SECRET
   ```

4. **Pair your phone** — see [Security > Pairing Your Phone](#pairing-your-phone) above

### MCP Servers (optional, for AI capabilities)
- **[PixelLab](https://github.com/pixellab-code/pixellab-mcp)** — AI pixel art generation. Get API key at [pixellab.ai/dashboard](https://pixellab.ai/dashboard)
- **[ElevenLabs](https://github.com/elevenlabs/elevenlabs-mcp)** — AI audio/music. Get API key at [elevenlabs.io](https://elevenlabs.io). Requires [uv](https://docs.astral.sh/uv/) (`pip install uv`)
- **[Meshy AI](https://github.com/pasie15/meshy-ai-mcp-server)** — 3D model generation (text-to-3D, image-to-3D, rigging, animation). Get API key at [meshy.ai](https://www.meshy.ai/)
- **[Mobile MCP](https://github.com/mobile-next/mobile-mcp)** — Device testing. Requires Node.js
- **Godot MCP** — Cloud-based, requires [Claude Max](https://claude.ai) subscription
- **[Unity MCP](https://github.com/CoplayDev/unity-mcp)** — Drives the running Unity editor (scenes, GameObjects, components, scripts, tests). Requires [uv](https://docs.astral.sh/uv/) and the MCP for Unity package installed in the project
- **Cloudflare MCP** — Cloud-based, requires [Claude Max](https://claude.ai) subscription

## API Reference

### Core Endpoints

The full list with request bodies is in [docs/api.md](docs/api.md).

| Group | Endpoints | Description |
|-------|-----------|-------------|
| **Apps** | `GET/POST/PATCH /api/apps` | CRUD for game projects, auto-scan for projects |
| **Issues** | `GET/POST/PATCH/DELETE /api/issues` | Bug tracking with priority, category, status |
| **Tasks** | `GET/POST/PATCH/DELETE /api/apps/{id}/tasks` | Task management with archiving and statistics |
| **Builds** | `GET /api/builds`, `POST /api/apps/{id}/deploy` | Build orchestration, Google Play + App Store upload, retry (`build_target`: `aab`, `apk`, `ios`, `dual`, …) |
| **Store status** | `GET /api/apps/{id}/store-status`, `POST /api/apps/{id}/store-status/refresh`, `POST /api/store-status/refresh` | Play tracks + App Store versions and builds per app |
| **Release** | `POST /api/apps/{id}/promote`, `POST /api/apps/{id}/submit-for-review` | Play track promotion; Apple attach + submit (with purchases, subscriptions, Game Center) |
| **Users** | `GET/POST/PATCH /api/users`, `POST /api/users/{id}/rotate-key` | Multi-user accounts and keys (admin only) |
| **Automations** | `GET/POST/PATCH/DELETE /api/automations` | Continuous automation loops, start/stop/run-once |
| **Studio** | `POST /api/studio/brainstorm`, `POST /api/apps/{id}/studio/{action}` | Game studio — brainstorm + 11 one-tap skill actions (`design-review`, `code-review`, `balance-check`, `consistency-check`, `tech-debt`, `asset-audit`, `content-audit`, `scope-check`, `perf-profile`, `art-bible`, `asset-spec`) |
| **Chat** | `POST /api/chat` | Context-aware AI conversation |
| **MCP** | `POST/DELETE /api/mcp/servers` | MCP server management, presets, per-app config |
| **GDD** | `GET/PUT /api/apps/{id}/gdd` | Game Design Document read/write |
| **Enhance** | `POST /api/apps/{id}/enhance` | AI-powered document improvement |
| **Logs** | `GET /api/logs` | Build and automation log viewer |
| **Health** | `GET /api/health` | Server status (no auth required) |

## Unity Support

Unity 6 Android projects are first-class alongside Flutter, Godot and Phaser: detection,
version bumping, head-less builds, and Google Play upload all work from the phone.

**What is different from the other engines:** Unity has no CLI export command. Every
build runs a static C# method inside the project, so a Unity project must ship its own
editor build script before Auto Game Builder can build it.

### Requirements

1. **Unity 6 with Android Build Support**, installed through Unity Hub. The path is
   auto-detected from the Hub folder and stored as `engines.unity_path` in
   `server/config/settings.json` — set it manually if you installed Unity elsewhere.
2. **An editor build script** at `Assets/Editor/BuildPlayer.cs` exposing three static
   methods on a `BuildPlayer` class:

   | Method | Build target | Output |
   |--------|--------------|--------|
   | `Aab()` | `aab` | `build/<slug>.aab` |
   | `Apk()` | `apk` | `build/<slug>.apk` |
   | `DebugApk()` | `debug` | `build/<slug>.apk` |

   The class may live in any namespace — it is read from the file, not assumed. If the
   script is missing, the build fails with that reason instead of producing nothing.
   Keystore passwords belong in environment variables read by that script, never in the
   project or in this repo.

### Adding a Unity project

Unity projects are **created in Unity Hub, then imported** — there is no scaffolding for
them yet (see the roadmap). Put the project under your `projects_root` and either:

- `POST /api/apps/scan` — registers new folders and refreshes the engine of existing ones, or
- `POST /api/apps/{id}/detect-engine` — re-reads one app's engine from disk.

Engine re-detection also runs automatically at server start, so a project **ported from
another engine** (for example Godot → Unity) starts reporting the new one on the next
restart without any manual edit.

### Versioning

Unity keeps two separate values in `ProjectSettings/ProjectSettings.asset`:

- `bundleVersion` — the display semver (`1.0.23`)
- `AndroidBundleVersionCode` — the integer Google Play orders uploads by (`24`)

The deploy pipeline bumps both on every `aab`/`apk` build, and the version code is always
incremented rather than derived from the patch number, so a minor bump can never repeat a
code Play has already seen. **When porting a project from another engine, copy the last
shipped version into these two fields first** — otherwise the first Unity upload starts at
code 1 and Play rejects it.

### Building

Unity locks a project folder while the editor has it open, so a head-less build **cannot
run while you have that project open in Unity**. The deploy engine checks for
`Temp/UnityLockfile` and refuses with a readable message rather than a wall of Unity log
output. Builds are serialized with Godot builds (both drive Gradle), write their full
editor log to `build/build_log.txt`, and are allowed up to 45 minutes — an IL2CPP Android
build compiles the whole scripting runtime and routinely runs past the Godot ceiling.

## Configuration

All configuration is stored in gitignored files (never committed):
- `server/config/settings.json` — tool paths, server settings, credentials
- `server/config/mcp_servers.json` — MCP server configs and API keys

Template files with empty values are committed for reference:
- `server/config/settings.example.json`

## For AI Agents

If you're an AI agent configuring this project, read [`AGENT_SETUP_GUIDE.md`](AGENT_SETUP_GUIDE.md) for complete instructions on JSON formats, tool search strategies, and configuration rules.

## Contributing

Contributions are welcome! Whether it's bug fixes, new features, documentation improvements, or translations — all pull requests are thoroughly reviewed. Feel free to open an issue to discuss ideas before submitting.

If you build something you think every user would benefit from, open a pull request — we'd love to see it.

**Maintainer:** [@Lifecharger](https://github.com/Lifecharger)

## Make It Yours

This project is meant to be forked and customized. Change the app name, the theme, the package name, the features — whatever fits your workflow. The setup wizard handles developer identity and package naming so your build is truly yours, not a clone.

Some ideas:
- Add your own AI prompts and automation scripts
- Swap the color scheme in `app/lib/theme/palette.dart`
- Add new build targets or deploy pipelines
- Integrate your own MCP servers for specialized tools
- Add custom studio knowledge files for your genre

## Your Creations

Games and apps you build with Auto Game Builder are **entirely yours**. You own all rights to your creations — sell them, publish them, modify them, do whatever you want. No attribution required, no revenue sharing, no restrictions. Auto Game Builder is just the tool; what you make with it belongs to you.

## Roadmap

- [x] **Meshy MCP Integration** — 3D model generation via Meshy AI
- [x] **Phaser Engine Support** — Full build pipeline for Phaser + Capacitor
- [x] **React Native Support** — Detection, tasks and AI runs
- [x] **Game Studio System** — AI-powered brainstorming, design review, and code review
- [x] **AI Chat** — Context-aware conversational interface with specialist routing
- [x] **Local AI** — Offline AI mode via Aider + Ollama
- [x] **Studio Actions Expansion** — 8 new one-tap skill buttons (consistency, tech-debt, asset-audit, content-audit, scope, perf, art-bible, asset-spec) distilled from the Claude Code Game Studios framework
- [x] **Unity Support** — Detection, head-less build pipeline, version bumping, and Google Play deployment for Unity 6 Android projects ([details](#unity-support))
- [x] **iOS / App Store Pipeline** — Flutter + Godot IPA builds, dual Android+iOS deploys, TestFlight upload, auto-attach, submit for review with purchases and Game Center
- [x] **Store Status** — Play tracks and App Store states on every card, promote and send-to-review from the phone
- [x] **Mac Host** — macOS launcher and launchd service
- [x] **Multi-User** — admin and member roles with per-user keys
- [x] **Demo Mode** — the companion app runs offline on sample data
- [ ] **iPhone App on the App Store**
- [ ] **Unity Project Scaffolding** — Create new Unity projects from the app (today they are created in Unity Hub and imported)
- [ ] **Genre Selection & Database** — Genre-based project templates with curated mechanics, assets, and configurations

## License

This project (Auto Game Builder itself) is licensed under the GNU General Public License v3.0 — see [LICENSE](LICENSE) for details. This license applies to the tool, not to what you create with it.
