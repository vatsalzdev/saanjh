# Saanjh Care

A calm, accessible Flutter app for older adults living with dementia, with
separate spaces for the person, their caregiver, and their doctor.

> **Status: Phase 1 — complete local core product, awaiting review.** The four
> games, patient home, music player, caregiver PIN, caregiver dashboard and
> read-only doctor dashboard are built on local SQLite. Firebase and everything
> after it are not started. See [What Phase 1 includes](#what-phase-1-includes)
> and [What is not built yet](#what-is-not-built-yet).

Saanjh Care is an activity app, not a medical device. Every number it shows
describes game activity only. Nothing here diagnoses, predicts, or monitors
cognitive decline, and no screen should ever be described as doing so.

---

## Safety and interaction principles

These are product rules, not preferences:

- **No failure states.** No red crosses, buzzers, scores out of ten, or "wrong"
  wording. A first wrong choice is softly disabled; a second wrong choice or a
  deliberate hint highlights the answer and records the question as *assisted*.
- **No timers in the patient's face.** No countdowns, hurries, flashing, or
  sudden motion. Game 4 uses slow, constant falling motion with floors of
  15 s (Easy), 12 s (Medium) and 10 s (Advanced), plus a Still Mode with no
  motion at all.
- **Taking a break is always allowed.** Leaving a game early is recorded as
  `exited_early`; it is never counted as a failure.
- **Patient Mode is a device mode, not a login.** A caregiver PIN guards the
  exit from Patient Mode. The first exit asks the caregiver to choose a PIN;
  after that the PIN is required, and it can be changed from the caregiver
  dashboard.
- **Caregiver and doctor screens never hide authorization in the UI.** Sample
  repositories filter by assignment, so an unassigned patient cannot be read
  even by guessing an ID.

## Verified toolchain

The project targets current stable versions; `pubspec.yaml` uses caret ranges and
`pubspec.lock` records the exact resolved versions. The Phase 1 build used:

| Tool | Version |
|---|---|
| Flutter | 3.50.1 (stable), Dart 3.14.0 |
| JDK | Temurin 17 |
| Android SDK | API 36 (Android 16), build-tools 36.0.0 |
| Gradle / AGP | from the Flutter 3.50.1 template |
| `go_router` | 18.1.4 |
| `flutter_riverpod` | 3.5.0 |
| `material_ui` | 1.11.1 |
| `shared_preferences` | 2.5.6 |
| `intl` | 0.20.3 |
| `uuid` | 4.6.0 |
| `drift` / `sqlite3_flutter_libs` | 2.35.4 / 0.5.42 |
| `fl_chart` | 1.3.1 |
| `just_audio` / `flutter_tts` | 0.10.6 / 4.2.5 |
| `image_picker` | 1.2.4 |
| `connectivity_plus` | 7.3.2 |
| `flutter_secure_storage` | 9.2.4 |

Flutter 3.50 moved Material out of the framework, so the app imports
`package:material_ui/material_ui.dart` instead of the deprecated
`package:flutter/material.dart`. Third-party packages already target this
package.

Android phones and tablets are the only supported targets. iOS and web are out
of scope and the platform folders are intentionally not created.

## Run it

```bash
flutter pub get
flutter gen-l10n
flutter run -d <android-device-id>
```

Checks:

```bash
flutter analyze
flutter test
```

If your shell does not know the toolchain:

```bash
export PATH="$HOME/development/flutter/bin:$HOME/development/jdk/Contents/Home/bin:$HOME/development/android-sdk/platform-tools:$PATH"
export JAVA_HOME="$HOME/development/jdk/Contents/Home"
export ANDROID_HOME="$HOME/development/android-sdk"
```

## Demo data

The app runs in **Sample Data Mode**. On first launch the demo content is
written once into a local SQLite database and read back through the same
repository interfaces that Firebase will implement later. Every caregiver and
doctor screen shows a visible "Demo data" notice; Patient Mode shows a compact
"Demo data" badge.

Sample content includes two assigned patients (Meera Sharma and Ravi Verma), a
third patient assigned to other professionals (Kamla Iyer, used by the
assignment tests), demo family portraits, two weeks of sessions, observations
and two alerts. Sample data is deterministic apart from dates, which are
relative to *now* so charts never look stale. Nothing is sent to a network.
Demo family portraits are OpenMoji faces, not photos of real people, and are
not presented as real family.

Game sessions, care notes, alert acknowledgements, settings edits and family
changes persist in SQLite and survive a restart. New photos are copied into the
app's documents directory, never left in a shared cache.

There is no fake Firebase success anywhere. Live repositories arrive with Firebase in a
later phase and will replace the sample implementations behind the same
interfaces.

## Architecture

```
lib/
  main.dart                     app startup, preferences, ProviderScope
  app.dart                      MaterialApp.router, theme, locale, delegates
  core/
    data_mode.dart              sample vs live
    l10n/                       locale state, extension, domain label mapping
    routing/                    GoRouter configuration and fade transitions
    theme/                      fixed palette, Noto Sans typography, ThemeData
    utils/                      localized date formatting
  data/
    local/                      Drift schema, seeding and SQLite repositories
    models/                     Patient, FamilyMember, GameSession, settings, alerts
    repositories/               abstract interfaces (assignment-scoped)
    sample/                     demo data and in-memory implementations
    providers/                  repository wiring
  features/
    welcome/                    role switcher, demo banner, privacy notice
    patient/                    patient home, music card, game entry
    caregiver/                  patient list, patient dashboard, notes, alerts
    doctor/                     patient list, read-only patient review
    family/                     family list, consent-aware editor
    dashboard/                  activity metrics and shared chart sections
    games/
      application/              question building and session recording
      domain/                   game types, difficulty, catalog, feedback rules
      presentation/             four games, shared chrome and choice cards
  core/
    audio/                      music player and speech service
    media/                      photo capture and document storage
    security/                   PIN hashing, PIN dialogs
    utils/                      localized date and number formatting
  l10n/                         ARB source and generated localizations
  shared/charts/                accessible fl_chart wrappers
  shared/widgets/               cards, async/error/empty states, summaries
```

Rules of the codebase:

- UI, domain logic, models and repositories stay in separate files and folders.
- IDs live in data and logic. User-visible text comes from `AppLocalizations`;
  a narrow guard flags single-quoted `Text('...')` literals in `lib/**`
  (`test/core/assets_test.dart:135-156`). It does not cover every literal form.
- Riverpod without code generation. GoRouter for navigation.
- The theme is a hand-built `ColorScheme`; `ColorScheme.fromSeed` is never used.

## Design system

Fixed palette:

| Token | Hex |
|---|---|
| Bright Ivory | `#FFF5E9` |
| Blush Rose | `#F0C2C8` |
| Bright Lavender | `#CDBCEB` |
| Royal Plum | `#805080` |
| Sunshine Champagne | `#F3D18D` |
| Deep Berry | `#55404C` |
| Coral Peach | `#EBAF9E` |

Pastels are surfaces and accents only. Body and heading text is Deep Berry, and
white on Royal Plum is used for primary buttons. Contrast is checked with a
token-pair test (`test/theme/color_contrast_test.dart`) in addition to the
palette subset in `test/core/theme_test.dart`. Minimum button height is 56 dp and
icons are large with generous spacing.

Noto Sans is bundled in four weights so no font is downloaded at runtime.

## Localization readiness

The app is English-only today but every string already flows through
`AppLocalizations`. To add a language:

1. Add `lib/l10n/app_<code>.arb`.
2. Add the `Locale` to `supportedLocales`.
3. Return its bundled font family from `AppTypography.typographyFor`.
4. Map the locale to a TTS voice in the audio service (audio is built in the next phase).
5. Add the language to `localeProvider` persistence tests.

`localeProvider` persists the chosen language code via `shared_preferences`.
Dates use `intl` with the active locale. Object names, categories, difficulty,
relationships, alert types and completion states are resolved through mapping
functions, never by comparing English strings.

### Shared object dataset

53 objects across 9 categories (kitchen, bathroom, bedroom, living room,
clothing, fruit, vegetable, animal, garden/outdoor), including Indian household
items such as tawa, lota, thali, chai cup, saree, kurta, sandal, diya and hand
fan. Artwork is bundled so every game works offline. See `ASSETS.md` for the
full inventory and source mapping.

## Metrics (fixed definitions)

- **Response Accuracy** = first-attempt correct answers ÷ all questions asked.
- **Assistance Rate** = hints used ÷ all questions asked. Replaying instructions
  does not count as a hint.
- **Completion Rate** = completed sessions ÷ started sessions. Early exits are
  recorded but never penalised.
- **Engagement Indicator** (0–100) = 60 × min(sessions in the last 7 days ÷
  caregiver's weekly target, 1) + 40 × completion rate in the last 7 days.
  It is an **activity-only** indicator. It is never a clinical score.
- **Alerts** are activity signals only: no activity for N days (default 3),
  reduced activity (default below 50% of the recent average), or increased
  assistance (default 1.5× baseline with a 0.3 floor), and only after at least
  14 days of history.

## Accessibility

- Text scales 1.5× and 2.0× are covered by widget tests with no overflow.
- Layouts reflow at narrow widths and large text; nothing relies on colour
  alone.
- Touch targets meet 48–56 dp; primary actions are much larger.
- Navigation transitions are gentle fades with no sliding or bouncing.
- Semantics labels are provided for composite cards and role entry points.
- Games honour Still Mode (no motion in the sorting game), use no timers or
  countdowns, and show feedback as text with a live-region announcement. The
  observation scene fades gently and also offers a "ready" action.
- Charts disable touch tooltips and expose a plain-text summary to screen
  readers, with a readable empty state when there is no data.

Automated text-scale, contrast, flow and persistence tests are declared under
`test/**`. This snapshot has no CI runner; run `flutter test` to verify them.

Manual checks done on the Android 16 emulator (Pixel-class, API 36): launch in
airplane mode, the whole caregiver dashboard including both charts at large
text, the doctor dashboard, game play with the soft-disable and assisted
feedback, leaving a game early, music play/pause and track switching, the
caregiver PIN (setup, wrong PIN rejected, correct PIN exit, PIN change), and
re-running the app with the system animation scale at 0 (Still Mode engaged, no
falling motion). Two issues found during these checks were fixed: chart date
labels could collide or clip at large text, and starting music could leave the
button stuck on "Play".

Still outstanding before sign-off: a TalkBack pass and an offline run on a
physical Android device (the emulator cannot represent a real device's
accessibility stack or radio).

## What Phase 1 includes

- Flutter project (Android only), fixed theme, bundled Noto Sans, generated
  localization delegates.
- 53-object shared catalog with bundled artwork and licence inventory.
- Domain models and repository interfaces for patients, family members,
  sessions, settings, observations and alerts. SQLite implementations back the
  app; in-memory sample implementations keep tests fast and assignment-scoped
  reads are enforced in both.
- Fixed metric calculations and alert thresholds in code.
- Welcome/role switcher with a visible demo notice and a privacy notice sheet.
- Patient home with four large game cards, an optional music card, and a
  caregiver exit guarded by a PIN.
- Four playable games sharing one errorless-feedback engine: Memory Recall, Who
  Is This?, What's Missing? and Where Does It Belong? Difficulty, question count
  and observation time come from caregiver settings.
- Session recording with the fixed metric definitions, saved locally and shown
  in caregiver and doctor charts.
- Caregiver dashboard per patient: 14-day session and accuracy charts, the five
  metrics, game settings, family profiles with photo consent, activity alerts,
  care notes and PIN change.
- Doctor dashboard per patient: the same activity charts and sessions,
  read-only, with an explicit non-clinical note.
- Drift/SQLite persistence with first-launch seeding, plus local files for
  family photos and three bundled original music loops.
- Locale persistence, localized date and number formatting, error/loading/empty
  states, friendly not-found page.
- Automated tests: palette and contrast, theme, catalog and assets, ARB
  placeholder documentation and no hardcoded widget text, feedback rules,
  question building, metrics and chart series, PIN hashing, SQLite repositories
  and seeding, navigation, locale persistence, caregiver/doctor flows, and
  1.5×/2.0× text scale.

## What is not built yet

Honest list for this phase:

- **No Firebase, authentication, sync, security rules, FCM or Cloud Functions.**
  Those belong to the product phases after the core app; no placeholder success
  states exist.
- **No Hindi or other locale yet.** Only `Locale('en')` is declared in
  `lib/core/l10n/supported_locales.dart`.
- Demo family "photos" are OpenMoji faces, not consented real photos.
- **Manual accessibility and offline checks** on a physical device are still
  outstanding (TalkBack and a real flight-mode run; the emulator checks above
  cover layout, reduced motion and offline launch).
- Music plays from the patient home only; it does not start automatically
  inside a game.
- The caregiver PIN can be reset on-device without the old PIN. The reset is
  labelled "Demo reset PIN" and requires a confirmation sheet
  (`lib/core/security/pin_dialogs.dart`). Biometric gating is deferred.
- Release signing reads `android/key.properties` (see `docs/DESIGN_SYSTEM.md`);
  a keystore must be supplied before shipping.

## Roadmap

Development is organised in reviewable phases.

- **Phase 1 — complete the local core product:** done in this build. Four
  playable games with the shared errorless-feedback engine, patient home with
  game cards, basic music player, caregiver PIN, caregiver editing flows,
  Drift/SQLite persistence, offline play, the caregiver dashboard, and the
  doctor dashboard with charts.
- **Phase 2 — connected care (product P1):** Firebase Auth, Firestore and
  Storage, local-first sync, security rules with tests, monthly charts, and
  message threads.
- **Phase 3 — proactive support (product P2):** FCM and Cloud Function alerts,
  voice messages, drag-and-drop sorting, background sync, playlists, and extra
  Memory Recall question types.

## Privacy and legal note

This repository contains demo data only. Any real deployment must:

- obtain informed consent from the person (or their legal guardian) and from
  anyone whose photo is used;
- allow consent to be withdrawn and a photo to be deleted everywhere;
- follow applicable health-data and privacy law in the deployment country;
- state clearly in-app and in any marketing that this is a non-clinical
  wellbeing activity, not diagnosis or treatment.

The in-app privacy notice and licence page cover this at a product level. They
are not legal advice.

## Asset licences

See `ASSETS.md` for the inventory and `LICENSES.md` for licence texts and
attribution. Bundled artwork is OpenMoji (CC BY-SA 4.0) and Noto Sans is under
the SIL Open Font License 1.1. Both licence texts ship with the app.
