# Art bible: Auto Game Builder app

The look of AGB's own app. The games it manages have their own art bible in their own folders. Values live in `app/lib/theme/palette.dart` (themes) and `app/lib/theme.dart` (state colours, shapes). If this file and the code differ, the code is right: correct this file.

## 1. The look in words

A quiet control room at night: deep navy surfaces, one coral accent, and a clear colour for every state. The app is a tool, not a game. It is calm and dense, and easy to read at a glance. Colour means something; it is never decoration.

## 2. Themes

The user picks one of five in Settings; the choice applies to the whole app at once. `navy` is the default and the brand.

| Colour | navy (dark) | light | neon (dark) | steampunk (dark) | pink (light) |
|---|---|---|---|---|---|
| `bgDark`, screen | `#1A1A2E` | `#F5F5F7` | `#050008` | `#2B1B0E` | `#FFE4EC` |
| `bgSidebar`, top and bottom bar | `#16213E` | `#FFFFFF` | `#0E0220` | `#3D2A18` | `#FFC9DD` |
| `bgCard`, cards and chips | `#0F3460` | `#FFFFFF` | `#1A0533` | `#4E3622` | `#FFF0F5` |
| `accent` | `#E94560` | `#3F51B5` | `#FF00FF` | `#B87333` | `#E91E63` |
| `success` | `#2ECC71` | `#2E7D32` | `#39FF14` | `#8FA055` | `#E57FBE` |
| `warning` | `#F39C12` | `#EF6C00` | `#FFD300` | `#D4A24C` | `#FF8FAB` |
| `error` | `#E74C3C` | `#C62828` | `#FF003C` | `#A0522D` | `#D81B60` |
| `info` | `#3498DB` | `#1565C0` | `#00F0FF` | `#8B7355` | `#AD1457` |

- Take colours from `AppColors` or `Theme.of(context)`, never as a number in a widget. A fixed white text is unreadable in the light themes.
- The name `bgDark` means "screen background", also in light themes.
- The accent marks the one main action of a screen, the selected tab and the focused field.
- A new theme is a new `AppPalette` with all eight colours; check text contrast on all three surfaces.

## 3. State colours

Every state has one colour everywhere, so the user need not read the word.

| Project (`statusColor`) | Task (`taskStatusColor`) | Task type (`taskTypeColor`) | Agent (`agentColor`) |
|---|---|---|---|
| idle: grey | pending: warning | issue: warning | claude: accent |
| queued: amber `#F1C40F` | in_progress: info | bug: error | gemini: info |
| building, deploying: info | completed: success | fix: info | codex: success |
| uploading: purple `#9B59B6` | **built: purple `#9B59B6`** | feature: success | local: warning |
| working: teal `#1ABC9C` | failed: error | idea: lilac `#AB47BC` | |
| fixing: warning | divided: blue `#3498DB` | | |
| error: error | | | |
| published: success | | | |

- Purple `built` is AGB's signature: the task is inside a real build. Use it for nothing else on a task.
- Store tracks: `storeTrackColor` in `app/lib/widgets/store_status_view.dart` (production and live `success`; beta, alpha and in review `warning`; internal and TestFlight `info`; else grey).
- An unknown state is grey, never a crash and never hidden.

## 4. Type

- The system font of the device, so all 20 languages, Arabic, Hindi, Thai and Asian scripts included, have their letters. No other text font is added.
- `BigShouldersDisplay` belongs to the start intro only.
- Sizes in use: 16 to 20 titles, 13 and 14 text, 11 and 12 details and chips, 10 the smallest. Bold for names and numbers, not for sentences.
- Translations are up to twice as long as English. Texts wrap or shorten with an ellipsis; a row of chips uses `Wrap`; a badge beside a title uses `Flexible`.

## 5. Shapes and parts

| Part | Values | Example |
|---|---|---|
| Card | radius 12, elevation 2, `bgCard` | `app/lib/widgets/app_build_card.dart` |
| Input, chip, small box | radius 8 | `inputDecorationTheme` in `theme.dart` |
| State chip | radius 4 to 8, the state colour as text and as a light tint behind it, 11 or 12 text | `_chip` in `store_status_view.dart` |
| Floating button | accent, white icon, one per screen | dashboard |
| Bottom bar | `bgSidebar`, accent when selected, grey otherwise | `app/lib/main.dart` |
| Sheets and dialogs | new things in a bottom sheet, questions in a dialog | `app/lib/widgets/create_task_sheet.dart` |
| Message | `AppToast`: near the top under the status bar, 2 to 4 seconds, blocks no tap | `app/lib/widgets/app_toast.dart` |

- Material 3. No own shadows, no gradients.
- The Android navigation bar has the colour of the app's bottom bar and matching icons on every page (`widgets/system_bars.dart`); never the system's grey veil.
- Nothing to read or tap under the status or navigation bar. Touch targets are at least 48 dp. Everything works at 360 dp width in portrait.
- Every list has four states: loading, empty (with a hint what to do), error (with Retry), content. Old content stays visible while it refreshes.
- Deleting, production and "send to review" always ask first; the dangerous button uses `error`.
- Arabic mirrors the layout. Pictures, logos, version numbers, paths and code are not mirrored.

## 6. Icons and pictures

- Material Icons only. Project types: `AppColors.appTypeIcon`. A project shows its own icon when it has one (`app/lib/widgets/cached_app_icon.dart`).
- No emoji in the app's texts.
- App icon: master `app/store_icon_1024.png`; Android sizes in `app/android/app/src/main/res/mipmap-*`, iPhone sizes in `app/ios/Runner/Assets.xcassets`, Windows in `app/windows/runner/resources`. Change all of them together, from the master.
- README pictures: `docs/screenshots/`, made in demo mode so no real project is visible. Store pictures follow the same rule.

## 7. Motion and sound

- Short and useful: tab changes fade in 200 ms, messages in 180 ms. Nothing loops except a progress sign for real work.
- A light vibration confirms a tap that starts something; a stronger one is for leaving the app.
- The start intro charges with the real start-up progress: long once a day, short otherwise, a tap skips it, a still picture with reduced motion. It is the only sound in the app. `app/lib/services/lifecharger_intro.dart` is the studio's common part (timing, skip, sound, places); do not change it. The look is `lifecharger_intro_look.dart`: a blueprint (`#0F3460`) gets built. Two robot arms set the coral ring plate by plate, amber blocks stack up in the bolt; at the hit the mark is pressed like a button and the drawn phones on two belts become real ones, each with a game. Gradients and lamps belong to this one screen only. Picture: `design/intro/sheet.jpg`, made with `flutter test tool/design/intro_sheet_test.dart` in `app/`.
- The launch screens (Android `splash_background`, iOS `LaunchScreen.storyboard`) have the intro's first colour; a test checks it.

## 8. Words

Short, plain and technical. Say what happened and what to do next: "Build failed: signing key missing", not "Oops!". Verbs for states ("Building", "Uploading"). Hardly ever an exclamation mark, no advertising. An error keeps the server's or the store's own message.

## 9. Do and don't

- Do look at `app_build_card.dart`, `store_status_view.dart` and `create_task_sheet.dart` before making a new screen, and copy their spacing and chips.
- Do check a new screen in `navy` and `light`, in German (long words) and in Arabic.
- Don't add a second accent, a colour for decoration, a new font, a SnackBar or a theme for one screen.
- Don't show an empty box, "coming soon" or an invented number while data is missing.
