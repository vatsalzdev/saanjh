/// How Who Is This? asks its question. If relationship options would contain
/// two correct answers (for example two daughters), the game falls back to
/// name options.
enum FamilyDisplayMode {
  relationship('relationship'),
  name('name');

  const FamilyDisplayMode(this.id);

  final String id;

  static FamilyDisplayMode fromId(String id) {
    return FamilyDisplayMode.values.firstWhere(
      (FamilyDisplayMode value) => value.id == id,
      orElse: () => FamilyDisplayMode.relationship,
    );
  }
}
