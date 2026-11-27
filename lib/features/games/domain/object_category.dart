/// Categories are IDs, not display text. A sorting object has exactly one
/// category so it has exactly one correct basket.
enum ObjectCategory {
  kitchen('kitchen'),
  bathroom('bathroom'),
  bedroom('bedroom'),
  livingRoom('living_room'),
  clothing('clothing'),
  fruit('fruit'),
  vegetable('vegetable'),
  animal('animal'),
  garden('garden');

  const ObjectCategory(this.id);

  final String id;

  static ObjectCategory fromId(String id) {
    return ObjectCategory.values.firstWhere(
      (ObjectCategory value) => value.id == id,
      orElse: () => ObjectCategory.kitchen,
    );
  }
}
