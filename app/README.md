<div align="center">

<img src="store_icon_1024.png" alt="AGB Companion" width="96" />

# AGB Companion

**The remote control for your [Auto Game Builder](../README.md) server.**

Android · iPhone · Windows — 7 languages — works without an account

<img src="../docs/screenshots/welcome.png" alt="Welcome screen" width="220" />&nbsp;&nbsp;<img src="../docs/screenshots/dashboard.png" alt="Dashboard" width="220" />

</div>

---

## What you can do with it

| Screen | What it is for |
|---|---|
| **Dashboard** | One card per game: engine, version, build state, task progress, and where each build is — every active Google Play track and the App Store state (live, in review, TestFlight, not released yet). Expand a card to release. |
| **Issues** | Bugs, features and ideas per game. Queue them for an AI agent, follow each task to *completed*, read the agent's answer. Studio reviews (design, code, balance, assets…) turn into tasks with one tap. |
| **Reports** | Build logs, AI session logs, store and analytics reports. |
| **Control** | Automation loops per game: which agent, how often, how long, start / stop / run once. |
| **Settings** | Theme, language, accounts, server connection, pairing, users (admins). |

**Releasing from the phone**
- **Build** Android, iOS or both at once (`dual`), with upload to Google Play and TestFlight
- **Promote to production** on Play when a test track is ahead of production
- **Send to review** on the App Store — attaches the newest TestFlight build and submits it, with the app's in-app purchases and Game Center items

**Delivery mode** (admins) — content delivery rules and storage buckets for apps that download content.

## Getting connected

1. Start your AGB server (see the [main README](../README.md#quick-start)).
2. Open the app and choose how to start:
   - **Sign in with Google** — your list of servers is kept in your Google Drive (app data folder)
   - **Sign in with Apple** (iPhone / Mac) — the list is kept on your Apple ID through the Lifecharger accounts server (server names and addresses only)
   - **Continue without an account** — everything works; the list stays on this device
   - **Try demo** — no server needed (see below)
3. Setup asks for your server address (or your Cloudflare Worker address when you connect from outside your network).
4. Pair: show the pairing QR code on the server machine (`python show_pairing_qr.py`, or Settings → Show Pairing QR Code in the Windows app), then on the phone **Settings → Scan QR Code to Pair**. The key is stored on the device only and sent only to your server.

Signed in with Apple and want out? **Settings → Apple Account → Delete account** removes the saved list and revokes the sign-in.

## Demo mode

**Try demo** runs the whole app offline on sample games, tasks and store states. Every request is answered in memory, nothing leaves the phone, and leaving the demo wipes it. It exists for App Review and for anyone who wants to look before installing a server.

## Building from source

Requirements: Flutter (Dart `^3.7`), plus Xcode + CocoaPods for iOS, Visual Studio for Windows.

```bash
flutter pub get
flutter build appbundle --release   # Google Play
flutter build apk --release         # sideload
flutter build ipa --release         # iPhone (on a Mac)
flutter build windows --release     # Windows desktop
```

Or let AGB build it like any other project: `POST /api/apps/{id}/deploy` with `{"build_target": "dual", "track": "internal", "upload": true}`.

Make it yours: change the package / bundle id, the app name, and `googleWebClientId` in `lib/config.dart` (your own Google OAuth client). For Sign in with Apple under your own bundle id you need your own accounts backend, or remove `AppleAuthService`.

## Project layout

```
lib/
  main.dart            app start, intro, MainShell (Code / Delivery modes)
  config.dart          server address, key, Google client id
  screens/             dashboard, issues, reports, control, settings, login, onboarding, delivery
  widgets/             cards, store status, task items, toasts
  models/              apps, builds, issues, store status
  services/            API client, sync + events, accounts (Google / Apple), cache, locale, demo/
  l10n/                ARB files (en, de, es, fr, ja, pt, tr) + generated localizations
test/                  widget and unit tests
```

## Languages

Every visible text comes from `lib/l10n/app_*.arb`. Add a key to **all seven** files, then run `flutter gen-l10n`; `test/l10n_keys_test.dart` fails if a language misses a key, drops a placeholder, or copies the English text.

## Checks

```bash
flutter analyze
flutter test
```

Keep both green before a build. UI rule: nothing the user reads or taps sits under the status bar or the navigation bar.
