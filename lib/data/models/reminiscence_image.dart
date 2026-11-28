/// A caregiver-supplied picture shown in Memory Lane.
class ReminiscenceImage {
  const ReminiscenceImage({
    required this.id,
    required this.patientId,
    required this.imagePath,
    required this.caption,
  });

  final String id;
  final String patientId;
  final String imagePath;
  final String caption;

  ReminiscenceImage copyWith({String? caption, String? imagePath}) {
    return ReminiscenceImage(
      id: id,
      patientId: patientId,
      imagePath: imagePath ?? this.imagePath,
      caption: caption ?? this.caption,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'patientId': patientId,
      'imagePath': imagePath,
      'caption': caption,
    };
  }

  factory ReminiscenceImage.fromJson(Map<String, Object?> json) {
    return ReminiscenceImage(
      id: json['id']! as String,
      patientId: json['patientId']! as String,
      imagePath: json['imagePath']! as String,
      caption: json['caption']! as String,
    );
  }
}
