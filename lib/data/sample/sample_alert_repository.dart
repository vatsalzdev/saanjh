import 'package:dementia_care/data/auth/data_authorization.dart';
import 'package:dementia_care/data/models/alert_record.dart';
import 'package:dementia_care/data/repositories/alert_repository.dart';
import 'package:dementia_care/data/sample/sample_data.dart';

class SampleAlertRepository implements AlertRepository {
  SampleAlertRepository(SampleData data, this._auth)
    : _alerts = List<AlertRecord>.of(data.alerts);

  final List<AlertRecord> _alerts;
  final DataAuthorizer _auth;

  @override
  Future<List<AlertRecord>> getAlerts(String patientId) async {
    await _auth.requirePatientAccess(patientId);
    return _for(patientId);
  }

  @override
  Stream<List<AlertRecord>> watchAlerts(String patientId) async* {
    yield await getAlerts(patientId);
  }

  @override
  Future<void> updateAlertState({
    required String patientId,
    required String alertId,
    required AlertState state,
    DateTime? reviewedAt,
    String? reviewedBy,
  }) async {
    await _auth.requireCaregiverWrite(patientId);
    final int index = _alerts.indexWhere(
      (AlertRecord alert) => alert.id == alertId && alert.patientId == patientId,
    );
    if (index < 0) return;
    _alerts[index] = _alerts[index].copyWith(
      state: state,
      reviewedAt: reviewedAt,
      reviewedBy: reviewedBy,
    );
  }

  List<AlertRecord> _for(String patientId) {
    final List<AlertRecord> alerts =
        _alerts.where((AlertRecord alert) => alert.patientId == patientId).toList()
          ..sort((AlertRecord a, AlertRecord b) => b.createdAt.compareTo(a.createdAt));
    return alerts;
  }
}
