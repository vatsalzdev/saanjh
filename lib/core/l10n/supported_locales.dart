import 'package:material_ui/material_ui.dart';

/// Locales the app can show today.
///
/// The app is English-only for now. Adding a language means:
/// 1. adding an `app_<code>.arb` file,
/// 2. adding its Locale here,
/// 3. returning its bundled font family from `AppTypography.typographyFor`,
/// 4. mapping the locale to a TTS voice in the audio service.
const List<Locale> supportedLocales = <Locale>[
  Locale('en'),
];
