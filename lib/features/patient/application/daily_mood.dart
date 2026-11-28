import 'package:dementia_care/core/l10n/locale_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A one-tap, non-clinical check-in. Moods are stored on this device only.
enum DailyMood { happy, okay, sad }

class DailyMoodService {
  DailyMoodService(this._preferences);

  final SharedPreferences _preferences;

  static const String preferenceKey = 'patient.dailyMood.v1';

  static String _key(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  String _entryKey(DateTime day) => '$preferenceKey.${_key(day)}';

  DailyMood? moodFor(DateTime day) {
    final String? raw = _preferences.getString(_entryKey(day));
    if (raw == null) return null;
    return DailyMood.values
        .cast<DailyMood?>()
        .firstWhere(
          (DailyMood? mood) => mood?.name == raw,
          orElse: () => null,
        );
  }

  Future<void> save(DailyMood mood, {DateTime? day}) async {
    await _preferences.setString(
      _entryKey(day ?? DateTime.now()),
      mood.name,
    );
  }

  /// Removes every stored mood; called when the profile is deleted.
  Future<void> clearAll() async {
    for (final String key in _preferences.getKeys().toList()) {
      if (key.startsWith(preferenceKey)) {
        await _preferences.remove(key);
      }
    }
  }
}

final Provider<DailyMoodService> dailyMoodServiceProvider =
    Provider<DailyMoodService>(
  (Ref ref) => DailyMoodService(ref.watch(sharedPreferencesProvider)),
);

final NotifierProvider<DailyMoodController, DailyMood?> dailyMoodProvider =
    NotifierProvider<DailyMoodController, DailyMood?>(DailyMoodController.new);

class DailyMoodController extends Notifier<DailyMood?> {
  @override
  DailyMood? build() => ref.watch(dailyMoodServiceProvider).moodFor(DateTime.now());

  Future<void> select(DailyMood mood) async {
    await ref.read(dailyMoodServiceProvider).save(mood);
    state = mood;
  }
}
