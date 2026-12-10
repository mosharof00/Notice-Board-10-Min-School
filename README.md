# Notice Board

[![CI](https://github.com/mosharof00/Notice-Board-10-Min-School/actions/workflows/ci.yml/badge.svg)](https://github.com/mosharof00/Notice-Board-10-Min-School/actions/workflows/ci.yml)

A calm, bilingual (English / বাংলা) notice board for students, built for the Ten Minute School **"Notice 101"** assessment.

Unread notices stand out, read ones fade back. Tapping a notice opens it in place and marks it read at once. If the save fails, the notice quietly flips back and offers **Retry**.

---

## Contents

1. [Demo](#demo)
2. [Screenshots](#screenshots)
3. [Features](#features)
4. [Getting started](#getting-started)
5. [How to see each state](#how-to-see-each-state)
6. [Architecture](#architecture)
7. [Key decisions](#key-decisions)
8. [Testing](#testing)
9. [What I cut](#what-i-cut)
10. [What I'd do with more time](#what-id-do-with-more-time)
11. [AI usage](#ai-usage)

---

## Demo

<p align="center">
  <img src="docs/demo.gif" width="270" alt="30-second demo of the notice board">
</p>

**30-second walkthrough:** [docs/demo.mp4](docs/demo.mp4). Recorded on an iPhone simulator.

1. Launch screen, then the 5-second skeleton while notices load.
2. Open a notice: it expands in place and the unread badge counts down.
3. Turn on "Fail next save" in the developer tools.
4. Open another notice: the save fails, the notice flips back to unread, then **Retry** saves it.
5. Swipe a notice to mark it unread, then **Undo**.
6. **Mark all read**, then the Unread filter shows "You're all caught up".
7. Switch to dark mode and বাংলা.

---

## Screenshots

| Notices | Loading | Notice opened | Save failed |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01_notices.png" width="200"> | <img src="docs/screenshots/02_loading.png" width="200"> | <img src="docs/screenshots/03_notice_opened.png" width="200"> | <img src="docs/screenshots/04_save_failed.png" width="200"> |
| **All caught up** | **Empty** | **Error** | **Dark · বাংলা** |
| <img src="docs/screenshots/05_all_caught_up.png" width="200"> | <img src="docs/screenshots/06_empty.png" width="200"> | <img src="docs/screenshots/07_error.png" width="200"> | <img src="docs/screenshots/08_dark_bangla.png" width="200"> |

---

## Features

### Must-haves

- **One screen.** Notices open in place; there is no detail screen.
- **Unread is clear without relying on colour.** Five cues are used together: a bold title, a "New" label with a dot, an accent bar, a filled category icon, and a screen-reader label.
- **Optimistic read.** Opening a notice marks it read and updates the badge at once. A failed save rolls back with a friendly snackbar and **Retry**. Raw errors are never shown.
- **Mark all read**, with the same rollback. It is disabled while saving or when nothing is unread.
- **Double-tap protection.** A second tap never sends a second request.
- **All / Unread filter** with a live unread count. An empty Unread view says "You're all caught up".
- **Pull to refresh** in every state, plus skeletons while loading.
- **Loading, empty and error states.** The error state has **Retry**, and turning off the internet really shows it.
- **Read state survives a restart.**
- **Mock API.** 12 notices in English and Bangla. Read flags are kept in memory, so the next GET reflects them.
- **Developer switches.** "Fail next load" and "Fail next save" each fire once, then turn themselves off.

### Bonus (all three done)

- **Category chips:** Exams, Classes, General.
- **Swipe to mark read or unread**, with **Undo**.
- **Attachment chip:** opens the notice's link in the browser.

### Polish

- Light and dark themes, from the brand colours.
- English and Bangla, with Bangla digits in times and counts ("২ ঘণ্টা আগে").
- Text scaling up to 200% and screen-reader labels.
- A branded app icon and launch screen.

---

## Getting started

**Requirements:** Flutter stable (built with **Flutter 3.47.7 / Dart 3.13.5**) and Xcode or Android Studio.

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`, `locale_keys.g.dart`) are committed, so no code generation is needed to run the app.

**Useful commands**

| Task | Command |
|---|---|
| Analyze | `flutter analyze` |
| Unit and widget tests | `flutter test` |
| Regenerate Riverpod / Freezed / JSON code | `dart run build_runner build -d` |
| Regenerate translation keys | `dart run easy_localization:generate -S assets/translations -f keys -o locale_keys.g.dart -O lib/core/l10n` |
| Retake the screenshots | `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/screenshots_test.dart -d <device>` |
| Replay the demo (for recording) | same command with `--target=integration_test/demo_recording_test.dart` |

**Platforms:** Android and iOS. iOS uses Swift Package Manager; there is no CocoaPods setup.

---

## How to see each state

Open **Settings** (the sliders icon, top right). The **Developer tools** section appears in debug builds only.

| State | How |
|---|---|
| **Loading** | Launch the app, or tap **Retry** on the error view. Loads take 5 seconds, as the brief asks. |
| **Empty** | Turn on **Return an empty list**, then pull to refresh. Or follow the brief: comment out the loop under `// EMPTY STATE DEMO` in [`lib/mock_backend/notice_store.dart`](lib/mock_backend/notice_store.dart). |
| **Error** | Turn off Wi-Fi and mobile data, then close and reopen the app. Turn the connection back on and tap **Retry**. On a simulator: show the empty state first, turn on **Fail next load**, then pull to refresh. |
| **Refresh failed** | With notices on screen, pull to refresh while offline (or with **Fail next load** on). The list stays and a snackbar offers **Retry**. |
| **Save failed + Retry** | Turn on **Fail next save**, then open any unread notice. |
| **All caught up** | Tap **Mark all read**, then the **Unread** chip. |
| **Persistence** | Open a few notices, close the app completely, and open it again. |

Timing lives in [`lib/core/config/app_config.dart`](lib/core/config/app_config.dart): 5 s for loads, 800 ms for saves.

---

## Architecture

Code is organised by feature, and each feature has three layers.

```
lib/
├── main.dart                 bootstrap: localization, preferences, ProviderScope
├── app/                      MaterialApp, router, di.dart (composition root)
├── core/
│   ├── network/              ApiClient.handleRequest, ApiException, connectivity check
│   ├── errors/               sealed AppFailure → friendly translated message
│   ├── l10n/                 locales, generated keys, relative time ("2 h ago")
│   ├── theme/                palette, light/dark themes, spacing/radii/colour tokens
│   ├── storage/ logging/ config/ widgets/
├── features/
│   ├── notices/
│   │   ├── domain/           Notice, NoticeFilter, NoticeRepository (abstract)
│   │   ├── data/             DTOs, remote data source, read-state store, repository impl
│   │   └── presentation/     controllers (Riverpod), screen, widgets
│   └── settings/             theme preference: domain / data / presentation
└── mock_backend/             the fake server: a Dio adapter + in-memory store
```

**How a request flows**

```
NoticesScreen ─▶ NoticesController ─▶ NoticeRepository (domain interface)
                                              │
                                     NoticeRepositoryImpl (data)
                                              │
                         NoticeRemoteDataSource ─▶ ApiClient (Dio)
                                                       │
                               ConnectivityInterceptor ─▶ MockBackendAdapter ─▶ NoticeStore
```

- **Dependency rule:** presentation → domain ← data. Screens never import the data layer, and [a test enforces it](test/architecture/presentation_dependencies_test.dart).
- **Composition root:** the domain declares its providers; [`app/di.dart`](lib/app/di.dart) binds them to the data implementations and the mock backend.
- **Swapping in a real backend** means dropping the mock adapter in `di.dart`. `ApiClient`, the data source and the repository stay the same.
- **Design tokens:** colours, spacing and corner radii are `ThemeExtension`s read as `context.colors`, `context.spacing` and `context.radii`. Widgets contain no hard-coded colours or magic numbers.

**Stack:** Riverpod 3 with code generation · go_router · Dio · Freezed + json_serializable · easy_localization · shared_preferences · connectivity_plus · shimmer · url_launcher.

---

## Key decisions

**Ambiguities in the brief**

| The brief says | What I did |
|---|---|
| Loads answer after "5 sec", but the mock API section says "about half a second" | Loads take **5 s**, so the skeleton can be checked. Saves take **800 ms**, so rollback demos aren't sluggish. Both are in `AppConfig`. |
| Sample times are clock times only (`"09:45:00"`), but the wireframe shows "2 h ago", "Yesterday", "Mon" | The JSON uses full timestamps. At startup the mock **shifts them to now**, so the labels look right whenever the app is opened. |
| "Turn off the internet" to see the error, but the API is local | A connectivity check runs before every request, so offline produces a real network error. That error goes through the same `ApiException` → `AppFailure` path as a real one. |
| Swipe to mark **unread** has no endpoint | Added `POST /notices/{id}/unread`, mirroring `/read`. |
| `GET /notices?filter=unread` is listed | Implemented and tested in the mock. The screen loads everything once and filters on the device: the badge needs the full list anyway, and switching chips should be instant, not another 5-second wait. |
| Category chips sit in the same row as All / Unread | One scrollable row of single-select chips: All · Unread (n) · Exams · Classes · General. |

**State and correctness**

- **Optimistic updates with safe rollback.** Every save carries a token, so a late failure can't undo a newer success. Mark-all takes a snapshot and rolls back only the notices it changed.
- **Saves made during a refresh are kept** when the refresh result arrives.
- **A failed refresh never hides your notices.** The list stays and a snackbar offers Retry. Only when there is nothing on screen does the full error view appear.
- **Read state is stored as a map** (`id → read`), not a set of read ids, so "mark unread" also survives a restart. It is written only after the server confirms.
- **The Unread view keeps a notice visible after you open it.** The list doesn't jump out from under your finger; it updates when you change the filter or refresh.

**Design and accessibility**

- The brand cyan `#0891B2` is only 3.7:1 on white, below the WCAG AA minimum for small text. It stays on fills and icons; small text uses `#0E7490` (5.4:1).
- Read notices fade through muted colours, not an `Opacity` widget, so the text stays readable.
- **Fonts are bundled:** Inter, with Noto Sans Bengali as the fallback. Runtime font downloads would fail in the offline demo, and Bangla must render correctly everywhere.
- The app icon is an original megaphone in the brand palette. No third-party logos are used.

**Boilerplate**

- I kept my boilerplate's fetch flow (`ApiClient.handleRequest`, `ApiException.fromDio`, the repository pattern) and replaced GetX with Riverpod.
- Errors now carry a type instead of being matched on their message text.

---

## Testing

61 tests: `flutter test`. CI runs format, analyze, tests and a generated-code check on every push.

| Layer | What is covered |
|---|---|
| Mock backend | routes, unread filter, in-memory flags, one-shot switches |
| Data | DTO parsing, mapping, persist-on-success, error → failure |
| Controllers | optimistic flip, rollback, double-tap guard, mark-all snapshot, stale-failure tokens, mark unread |
| Widgets | every state, expand + badge, snackbar + Retry, caught-up view, swipe + Undo, attachment chip, a narrow phone at 200% text in dark Bangla |
| Architecture | presentation never imports data |
| Integration | drives the real app to produce the screenshots and the demo |

---

## What I cut

- **Pagination.** 12 notices fit on one screen, so a paged API would be guesswork.
- **Golden (pixel) tests.** Widget tests check behaviour; the screenshots were checked by eye.
- **Landscape on phones.** Portrait only; tablets get a centred column with a maximum width.
- **Release setup:** signing, flavours and per-ABI APK splits.
- **A real backend.** It is out of scope for the brief; the mock speaks real HTTP through Dio.

## What I'd do with more time

- **Offline cache:** show the last loaded notices when offline, not just the error state.
- **An offline save queue:** reads made offline would sync on their own when the connection returns.
- **Push notifications** that open the right notice through a go_router deep link.
- **Golden tests** in both themes and languages, plus integration tests on an emulator in CI.
- **Search,** and grouping by day ("Today", "Earlier this week").
- **Crash reporting and analytics** for read rates.

---

## AI usage

I used Claude Code and Codex. Every prompt is logged, verbatim and in order, in [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md).
