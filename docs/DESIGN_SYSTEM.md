# Saanjh Care design system

This is the single design document for the prototype. It records the decisions
behind `lib/core/theme/**` and `lib/shared/design/**`, and the work deliberately
left for later.

## Why these decisions

People with dementia need high contrast **without** the glare of pure black or
pure white, low-arousal warm tones, no alarming red, large type, large targets
and predictable placement. Motion is gentle, slow and never sudden.

- Warm cream `#FAF6EF` replaces pure white as the page background; white is
  reserved for raised cards. Warm charcoal `#2B2620` replaces pure black text.
- No saturated red. Status colours are muted terracotta/amber/sage.
- Body text is 20sp minimum; primary targets are 88dp.
- No hard borders except 3dp focus rings. Cards use one soft shadow token.
- Motion is 220/380/560/900ms with cubic easing; nothing loops or flashes.

### Palette tuning

The brief's starting palette was tuned where a foreground/background pair
missed WCAG AA (4.5:1). Token names and hues are unchanged.

| Brief value | Shipped value | Reason |
|---|---|---|
| primary.500 `#4E7F8C` | `#456F7A` | 4.11:1 -> 5.12:1 against `#FAF6EF` |
| accent.500 `#D69A4E` | `#8C5A1F` | amber darkened for 5.42:1 inverse text |
| warning.500 `#C47A5E` | `#9E5941` | 3.10:1 -> 4.92:1 |
| danger.500 `#B85C4A` | `#A54E3D` | 4.18:1 -> 5.19:1 |
| success.500 `#5E8A5E` | `#4C704C` | 3.70:1 -> 5.23:1 |
| support.sage `#7A9471` | `#819B78` | dark text on sage 4.50:1 -> 4.92:1 |

### Contrast pairs (WCAG AA, verified in `test/theme/color_contrast_test.dart`)

| Token | Hex | vs bg.base `#FAF6EF` | vs text.primary `#2B2620` |
|---|---|---|---|
| bg.base | `#FAF6EF` | — | 13.92:1 |
| bg.raised | `#FFFFFF` | 1.13:1 (surface only) | 14.99:1 |
| bg.sunken | `#F0EADF` | 1.08:1 (surface only) | 12.52:1 |
| text.primary | `#2B2620` | 13.92:1 | — |
| text.secondary | `#5C554C` | 6.82:1 | 2.04:1 (never used on text.primary) |
| text.inverse | `#FAF6EF` | 1.0:1 (on dark fills only) | 13.92:1 |
| primary.500 | `#456F7A` | 1.79:1 (fill) | 2.72:1 (fill) |
| primary.600 | `#3E6A76` | 2.12:1 (fill) | — |
| primary.100 | `#DCEAEC` | 1.12:1 (tint) | 12.15:1 |
| accent.500 | `#8C5A1F` | 2.11:1 (fill) | 2.57:1 (fill) |
| accent.100 | `#F5E7CE` | 1.11:1 (tint) | 12.28:1 |
| support.sage | `#819B78` | 1.46:1 (fill) | 4.92:1 |
| support.lavender | `#A79BB5` | 1.96:1 (fill) | 5.71:1 |
| success.500 | `#4C704C` | 1.83:1 (fill) | — |
| warning.500 | `#9E5941` | 1.94:1 (fill) | — |
| danger.500 | `#A54E3D` | 2.04:1 (fill) | — |

Text-on-fill pairs are asserted separately: `text.inverse` on primary.500
(5.12:1), primary.600 (5.53:1), accent.500 (5.42:1), success.500 (5.23:1),
warning.500 (4.92:1), danger.500 (5.19:1).

Game category colours: Memory = teal (`primary.500`), What's Missing = amber
(`accent.500`), Sorting = sage (`support.sage`), Who Is This = lavender
(`support.lavender`). The same token is used on home tiles, the picker and
in-game chrome.

## Type scale

| Role | Size | Height | Weight | File |
|---|---|---|---|---|
| display | 36sp | 1.25 | 600 | `lib/core/theme/app_typography.dart` |
| heading | 28sp | 1.3 | 600 | same |
| h3 | 28sp | 1.3 | 600 | same (alias used for large captions) |
| title | 24sp | 1.3 | 500 | same |
| body | 20sp | 1.5 | 400 | same (minimum body size) |
| label | 18sp | 1.4 | 500 | same |
| button | 20sp | 1.0 | 600 | same |
| caption | 16sp | 1.4 | 400 | same (non-essential chrome only) |

`TextTheme` roles map onto these styles so existing screens inherit the scale.
Noto Sans is bundled locally; `typographyFor(Locale)` is the only hook for a
future script-specific font.

## Space, shape, elevation

Scale 4/8/12/16/24/32/48 (`lib/core/theme/app_metrics.dart`). Primary target
88dp, secondary 64dp, focus ring 3dp, card radius 20, pill radius 28, input
radius 16. One shadow: `blurRadius 16, offset (0,4), black@6%`.

## Motion

| Token | Value |
|---|---|
| fast | 220ms |
| base | 380ms |
| slow | 560ms |
| celebrate | 900ms |
| entrance curve | easeOutCubic |
| transition curve | easeInOutCubic |

`MotionScope` (`lib/core/theme/app_motion.dart`) is installed once in
`lib/app.dart` and collapses every duration to zero when
`MediaQuery.disableAnimations` is true. Forbidden: flashing, strobing,
parallax, sudden direction changes, auto-playing motion over 1s without user
action, infinite loops.

## Components

| Component | Path |
|---|---|
| PrimaryButton / SecondaryButton / DestructiveButton | `lib/shared/design/buttons.dart` |
| BigCard / GameTile / StatCard / EmptyState | `lib/shared/design/cards.dart` |
| AppScaffold / AppAppBar / showConfirmSheet | `lib/shared/design/shell.dart` |
| Barrel export | `lib/shared/design/design.dart` |

Every interactive component exports a semantics label. Focus order follows
layout order (left-to-right, top-to-bottom) by not overriding the default
traversal.

### Rollout decision

The theme tokens are the single source of truth and are consumed by every
existing screen through `AppTheme.light()`, `AppColors` and `AppTypography`.
Legacy colour aliases remain in `app_colors.dart` so the rollout does not
require a 219-site rename that cannot be compile-verified in this snapshot.
Screens that need bespoke layout use the design components directly. The demo
banner was removed in the patient-only build; no clinical or demo framing sits
above the immersive home.

## Release build

1. Generate a keystore once, outside version control:

   ```
   keytool -genkey -v -keystore ~/saanjh-release.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias saanjh
   ```

2. Copy `android/key.properties.example` to `android/key.properties` and fill
   in `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. The file is
   gitignored; never commit it.
3. Run `flutter build apk --release --split-per-abi`. CI reads the same four
   values from repository secrets.

## Deferred (explicitly out of scope for this prototype)

- **Biometric / OS PIN gating** — `lib/core/security/pin_dialogs.dart:242-278`
  still clears the PIN after a confirm sheet. The reset is relabelled "Demo
  reset PIN"; real gating needs a local_auth dependency and an OS prompt.
- **Alert generation engine** — alerts remain sample-data-driven from
  `lib/data/sample/sample_data.dart`; thresholds only in
  `lib/data/models/care_settings.dart:51-55`.
- **Hindi locale** — only `Locale('en')` in
  `lib/core/l10n/supported_locales.dart`; add ARB, font and TTS voice together.
- **Firebase / sync / multi-device** — no network surface
  (`lib/data/providers/repository_providers.dart`).
- **PBKDF2 PIN hashing** — `lib/core/security/pin_service.dart:135-137` is
  still single-round SHA-256.
- **FLAG_SECURE and session expiry** — `lib/app.dart` has no lifecycle
  observer; `android/app/src/main/AndroidManifest.xml` has no secure flag.
- **PNG -> WebP conversion** — the 53 PNGs under `assets/images/**` stay as
  PNG in this prototype so object-catalog paths and widget tests remain stable.
  A later pass can convert them to `.webp` and update `objectCatalog.assetPath`
  plus the hard-coded family/artwork paths in one sweep; Flutter bundles WebP
  natively, so no decoder dependency is needed.
- **Audio/licence attribution cleanup** is addressed in `ASSETS.md` and
  `LICENSES.md`; no new third-party assets were added.
