import 'package:dementia_care/core/l10n/supported_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` with the real instance. Tests override it too, so no
/// widget ever reaches for platform storage directly.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((Ref ref) {
      throw UnimplementedError(
        'sharedPreferencesProvider must be overridden in main() or in a test.',
      );
    });

final NotifierProvider<LocaleController, Locale> localeProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// Holds the current locale and persists the choice locally.
///
/// The app supports one locale today, but this is the hook future languages
/// use. The preference is a language code, never display text.
class LocaleController extends Notifier<Locale> {
  static const String preferenceKey = 'app.locale';

  @override
  Locale build() {
    final SharedPreferences preferences = ref.read(sharedPreferencesProvider);
    final String? storedCode = preferences.getString(preferenceKey);
    if (storedCode == null) {
      return supportedLocales.first;
    }
    for (final Locale locale in supportedLocales) {
      if (locale.languageCode == storedCode) {
        return locale;
      }
    }
    return supportedLocales.first;
  }

  Future<void> setLocale(Locale locale) async {
    final bool isSupported = supportedLocales.any(
      (Locale item) => item.languageCode == locale.languageCode,
    );
    if (!isSupported || state.languageCode == locale.languageCode) {
      return;
    }
    state = locale;
    await ref
        .read(sharedPreferencesProvider)
        .setString(preferenceKey, locale.languageCode);
  }
}
