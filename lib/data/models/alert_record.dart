/// Activity-based alert types. These are never clinical conclusions.
enum AlertType {
  noActivity('no_activity'),
  reducedActivity('reduced_activity'),
  increasedAssistance('increased_assistance');

  const AlertType(this.id);

  final String id;

  static AlertType fromId(String id) {
    return AlertType.values.firstWhere(
      (AlertType value) => value.id == id,
      orElse: () => AlertType.noActivity,
    );
  }
}

enum AlertState {
  newAlert('new'),
  acknowledged('acknowledged'),
  reviewed('reviewed');

  const AlertState(this.id);

  final String id;

  static AlertState fromId(String id) {
    return AlertState.values.firstWhere(
      (AlertState value) => value.id == id,
      orElse: () => AlertState.newAlert,
    );
  }
}

/// An in-app alert with supporting numbers. The UI turns [type] and
/// [supportingData] into neutral, localized wording.
class AlertRecord {
  const AlertRecord({
    required this.id,
    required this.patientId,
    required this.type,
    required this.state,
    required this.createdAt,
    this.reviewedAt,
    this.reviewedBy,
    this.supportingData = const <String, num>{},
  });

  final String id;
  final String patientId;
  final AlertType type;
  final AlertState state;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final Map<String, num> supportingData;

  AlertRecord copyWith({
    AlertState? state,
    DateTime? reviewedAt,
    String? reviewedBy,
  }) {
    return AlertRecord(
      id: id,
      patientId: patientId,
      type: type,
      state: state ?? this.state,
      createdAt: createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      supportingData: supportingData,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'patientId': patientId,
      'type': type.id,
      'state': state.id,
      'createdAt': createdAt.toIso8601String(),
      'reviewedAt': reviewedAt?.toIso8601String(),
      'reviewedBy': reviewedBy,
      'supportingData': supportingData,
    };
  }

  factory AlertRecord.fromJson(Map<String, Object?> json) {
    final Object? reviewedAt = json['reviewedAt'];
    final Object? data = json['supportingData'];
    return AlertRecord(
      id: json['id']! as String,
      patientId: json['patientId']! as String,
      type: AlertType.fromId(json['type']! as String),
      state: AlertState.fromId(json['state']! as String),
      createdAt: DateTime.parse(json['createdAt']! as String),
      reviewedAt: reviewedAt is String ? DateTime.parse(reviewedAt) : null,
      reviewedBy: json['reviewedBy'] as String?,
      supportingData: data is Map<String, Object?>
          ? <String, num>{
              for (final MapEntry<String, Object?> entry in data.entries)
                if (entry.value is num) entry.key: entry.value! as num,
            }
          : const <String, num>{},
    );
  }
}
