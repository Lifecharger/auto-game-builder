# AGB Companion

The phone and desktop app for [Auto Game Builder](../README.md). It talks to your own AGB server and lets you run your whole studio from your pocket.

Runs on **Android**, **iPhone** and **Windows**.

## What it does

- **Dashboard** — one card per game: engine, version, build state, and where each build is on Google Play (every active track) and the App Store (live, in review, TestFlight). Tap a card to see every channel and to release.
- **Release from the phone** — promote a Play test track to production; send the newest TestFlight build to App Review (attach + submit in one tap).
- **Builds** — one-tap Android, iOS or dual (Android + iOS) builds with upload, and a live build queue.
- **Issues and tasks** — report bugs and ideas, queue AI fixes, follow each task until it is done.
- **Studio actions** — design, code, balance and asset reviews that turn into tasks for the AI agents.
- **Reports and control** — store and analytics reports, server controls, multi-user management for admins.
- **Accounts are optional** — continue without an account, or sign in with Google (server list in Google Drive) or Apple (server list on your Apple ID, iPhone/Mac).
- **Demo mode** — tap **Try demo** on the first screen to explore the app offline on sample data. No server needed, nothing is sent anywhere, and leaving the demo wipes it.

## Connecting to your server

1. Start the AGB server (see the main README).
2. On the server, show the pairing QR code; in the app, open Settings → **Scan QR Code to Pair**.
3. The app stores the server address and your key on the device only.

## Building

```bash
flutter pub get
flutter build appbundle --release  # Google Play
flutter build ipa --release        # iPhone (Mac with Xcode)
flutter build windows --release    # Windows desktop
```

Or let AGB build it like any other project: `POST /api/apps/{id}/deploy` with `build_target: "dual"`.

## Tests

```bash
flutter analyze
flutter test
```

Store-status logic lives in `lib/models/store_status.dart` and `lib/widgets/store_status_view.dart`; the demo backend in `lib/services/demo/`.
