import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinVerificationResult {
  const PinVerificationResult._({
    required this.success,
    required this.locked,
    required this.remainingAttempts,
  });

  const PinVerificationResult.success()
      : this._(success: true, locked: false, remainingAttempts: null);

  const PinVerificationResult.failure({int? remainingAttempts})
      : this._(
          success: false,
          locked: false,
          remainingAttempts: remainingAttempts,
        );

  const PinVerificationResult.locked()
      : this._(success: false, locked: true, remainingAttempts: 0);

  final bool success;
  final bool locked;
  final int? remainingAttempts;
}

/// Stores the caregiver PIN as a salted hash, never as plain text.
abstract interface class PinService {
  Future<bool> hasPin();

  Future<void> setPin(String pin);

  Future<PinVerificationResult> verify(String pin);

  Future<void> clearPin();
}

class SecurePinService implements PinService {
  SecurePinService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _recordKey = 'caregiver.pin.record.v1';
  static const String _legacyHashKey = 'caregiver.pin.hash';
  static const String _legacySaltKey = 'caregiver.pin.salt';
  static const int maxAttempts = 5;
  static const Duration lockDuration = Duration(minutes: 5);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> hasPin() async {
    final _PinRecord? record = await _readRecord();
    return record != null;
  }

  @override
  Future<void> setPin(String pin) async {
    _validatePin(pin);
    final String salt = _randomSalt();
    final _PinRecord record = _PinRecord(
      hash: hashPin(pin, salt),
      salt: salt,
      failedAttempts: 0,
      lockedUntil: null,
    );
    await _writeRecord(record);
    await _storage.delete(key: _legacyHashKey);
    await _storage.delete(key: _legacySaltKey);
  }

  @override
  Future<PinVerificationResult> verify(String pin) async {
    if (!_isValidPin(pin)) {
      return const PinVerificationResult.failure();
    }
    final _PinRecord? record = await _readRecord();
    if (record == null) {
      return const PinVerificationResult.failure();
    }
    final DateTime now = DateTime.now();
    final DateTime? lockedUntil = record.lockedUntil;
    if (lockedUntil != null && lockedUntil.isAfter(now)) {
      return const PinVerificationResult.locked();
    }
    if (constantTimeEquals(hashPin(pin, record.salt), record.hash)) {
      if (record.failedAttempts != 0 || record.lockedUntil != null) {
        await _writeRecord(record.copyWith(failedAttempts: 0, clearLock: true));
      }
      return const PinVerificationResult.success();
    }
    final int failedAttempts = record.failedAttempts + 1;
    final bool locked = failedAttempts >= maxAttempts;
    await _writeRecord(
      record.copyWith(
        failedAttempts: locked ? 0 : failedAttempts,
        lockedUntil: locked ? now.add(lockDuration) : null,
        clearLock: !locked,
      ),
    );
    if (locked) {
      return const PinVerificationResult.locked();
    }
    return PinVerificationResult.failure(
      remainingAttempts: maxAttempts - failedAttempts,
    );
  }

  @override
  Future<void> clearPin() async {
    await _storage.delete(key: _recordKey);
    await _storage.delete(key: _legacyHashKey);
    await _storage.delete(key: _legacySaltKey);
  }

  static void _validatePin(String pin) {
    if (!_isValidPin(pin)) {
      throw ArgumentError('PIN must be exactly 4 digits.');
    }
  }

  static bool _isValidPin(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

  static String _randomSalt() {
    return base64UrlEncode(
      List<int>.generate(24, (_) => Random.secure().nextInt(256)),
    );
  }

  static String hashPin(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }

  static bool constantTimeEquals(String a, String b) {
    final List<int> aa = utf8.encode(a);
    final List<int> bb = utf8.encode(b);
    if (aa.length != bb.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < aa.length; i++) {
      diff |= aa[i] ^ bb[i];
    }
    return diff == 0;
  }

  Future<_PinRecord?> _readRecord() async {
    final String? raw = await _storage.read(key: _recordKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) {
          final _PinRecord record = _PinRecord.fromJson(decoded);
          if (record.hash.isNotEmpty && record.salt.isNotEmpty) {
            return record;
          }
        }
      } on Object {
        return null;
      }
      return null;
    }

    final String? hash = await _storage.read(key: _legacyHashKey);
    final String? salt = await _storage.read(key: _legacySaltKey);
    if (hash == null || salt == null) {
      return null;
    }
    final _PinRecord legacy = _PinRecord(
      hash: hash,
      salt: salt,
      failedAttempts: 0,
      lockedUntil: null,
    );
    await _writeRecord(legacy);
    await _storage.delete(key: _legacyHashKey);
    await _storage.delete(key: _legacySaltKey);
    return legacy;
  }

  Future<void> _writeRecord(_PinRecord record) {
    return _storage.write(key: _recordKey, value: jsonEncode(record.toJson()));
  }
}

class _PinRecord {
  const _PinRecord({
    required this.hash,
    required this.salt,
    required this.failedAttempts,
    required this.lockedUntil,
  });

  factory _PinRecord.fromJson(Map<String, Object?> json) {
    final Object? lockedUntilRaw = json['lockedUntil'];
    return _PinRecord(
      hash: json['hash'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      failedAttempts: (json['failedAttempts'] as num?)?.toInt() ?? 0,
      lockedUntil: lockedUntilRaw is String
          ? DateTime.tryParse(lockedUntilRaw)
          : null,
    );
  }

  final String hash;
  final String salt;
  final int failedAttempts;
  final DateTime? lockedUntil;

  Map<String, Object?> toJson() => <String, Object?>{
        'version': 1,
        'hash': hash,
        'salt': salt,
        'failedAttempts': failedAttempts,
        'lockedUntil': lockedUntil?.toIso8601String(),
      };

  _PinRecord copyWith({
    int? failedAttempts,
    DateTime? lockedUntil,
    bool clearLock = false,
  }) {
    return _PinRecord(
      hash: hash,
      salt: salt,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntil: clearLock ? null : (lockedUntil ?? this.lockedUntil),
    );
  }
}

/// In-memory fake for widget tests and design previews.
class InMemoryPinService implements PinService {
  String? _hash;
  String? _salt;
  int _failedAttempts = 0;
  DateTime? _lockedUntil;

  @override
  Future<bool> hasPin() async => _hash != null;

  @override
  Future<void> setPin(String pin) async {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      throw ArgumentError('PIN must be exactly 4 digits.');
    }
    _salt = 'test-salt';
    _hash = SecurePinService.hashPin(pin, _salt!);
    _failedAttempts = 0;
    _lockedUntil = null;
  }

  @override
  Future<PinVerificationResult> verify(String pin) async {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      return const PinVerificationResult.failure();
    }
    if (_salt == null || _hash == null) {
      return const PinVerificationResult.failure();
    }
    final DateTime now = DateTime.now();
    if (_lockedUntil != null && _lockedUntil!.isAfter(now)) {
      return const PinVerificationResult.locked();
    }
    if (SecurePinService.constantTimeEquals(
      SecurePinService.hashPin(pin, _salt!),
      _hash!,
    )) {
      _failedAttempts = 0;
      _lockedUntil = null;
      return const PinVerificationResult.success();
    }
    _failedAttempts++;
    if (_failedAttempts >= SecurePinService.maxAttempts) {
      _failedAttempts = 0;
      _lockedUntil = now.add(SecurePinService.lockDuration);
      return const PinVerificationResult.locked();
    }
    return PinVerificationResult.failure(
      remainingAttempts: SecurePinService.maxAttempts - _failedAttempts,
    );
  }

  @override
  Future<void> clearPin() async {
    _hash = null;
    _salt = null;
    _failedAttempts = 0;
    _lockedUntil = null;
  }
}

final pinServiceProvider = Provider<PinService>(
  (Ref ref) => SecurePinService(),
);
