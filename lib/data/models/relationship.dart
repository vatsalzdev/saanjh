/// Relationships are stored as IDs and localized at display time. User-entered
/// names stay exactly as typed.
enum Relationship {
  mother('mother'),
  father('father'),
  son('son'),
  daughter('daughter'),
  spouse('spouse'),
  wife('wife'),
  husband('husband'),
  brother('brother'),
  sister('sister'),
  sibling('sibling'),
  grandchild('grandchild'),
  friend('friend'),
  other('other');

  const Relationship(this.id);

  final String id;

  static Relationship fromId(String id) {
    return Relationship.values.firstWhere(
      (Relationship value) => value.id == id,
      orElse: () => Relationship.other,
    );
  }
}
