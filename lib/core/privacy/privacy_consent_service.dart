import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores local privacy acknowledgements. This is device-local only; there is
/// no cloud sync, account, or remote consent record.
class PrivacyConsentService {
  PrivacyConsentService(this._preferences);

  final SharedPreferences _preferences;

  static const String privacyNoticeAcknowledgedKey =
      'privacy.notice.acknowledged.v1';
  static const String privacyNoticeAcknowledgedAtKey =
      'privacy.notice.acknowledgedAt.v1';

  bool get hasAcknowledgedPrivacyNotice =>
      _preferences.getBool(privacyNoticeAcknowledgedKey) ?? false;

  DateTime? get privacyNoticeAcknowledgedAt {
    final String? raw = _preferences.getString(privacyNoticeAcknowledgedAtKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> acknowledgePrivacyNotice() async {
    await _preferences.setBool(privacyNoticeAcknowledgedKey, true);
    await _preferences.setString(
      privacyNoticeAcknowledgedAtKey,
      DateTime.now().toIso8601String(),
    );
  }

  Future<void> withdrawPrivacyNotice() async {
    await _preferences.setBool(privacyNoticeAcknowledgedKey, false);
    await _preferences.remove(privacyNoticeAcknowledgedAtKey);
  }
}

final privacyConsentServiceProvider = Provider<PrivacyConsentService>((ref) {
  throw UnimplementedError('Override privacyConsentServiceProvider in main');
});

final privacyNoticeAcknowledgedProvider = StateProvider<bool>((ref) {
  return ref.watch(privacyConsentServiceProvider).hasAcknowledgedPrivacyNotice;
});
