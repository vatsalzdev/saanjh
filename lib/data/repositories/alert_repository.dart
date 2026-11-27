import 'package:dementia_care/data/models/alert_record.dart';

abstract interface class AlertRepository {
  Future<List<AlertRecord>> getAlerts(String patientId);

  Stream<List<AlertRecord>> watchAlerts(String patientId);

  Future<void> updateAlertState({
    required String patientId,
    required String alertId,
    required AlertState state,
    DateTime? reviewedAt,
    String? reviewedBy,
  });
}
