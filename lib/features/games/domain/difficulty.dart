/// Difficulty is a caregiver choice, never an automatic judgement about a
/// person. The numbers below only describe game presentation.
enum Difficulty {
  easy('easy'),
  medium('medium'),
  advanced('advanced');

  const Difficulty(this.id);

  final String id;

  static Difficulty fromId(String id) {
    return Difficulty.values.firstWhere(
      (Difficulty value) => value.id == id,
      orElse: () => Difficulty.easy,
    );
  }

  /// Number of baskets in Where Does It Belong?.
  int get sortingBasketCount => switch (this) {
    Difficulty.easy => 2,
    Difficulty.medium => 3,
    Difficulty.advanced => 4,
  };

  /// Minimum time an object takes to reach the baskets. Difficulty never
  /// comes from speed; these are floors, not targets.
  Duration get sortingFallDuration => switch (this) {
    Difficulty.easy => const Duration(seconds: 15),
    Difficulty.medium => const Duration(seconds: 12),
    Difficulty.advanced => const Duration(seconds: 10),
  };

  int get memoryMinObjects => switch (this) {
    Difficulty.easy => 2,
    Difficulty.medium => 3,
    Difficulty.advanced => 4,
  };

  int get memoryMaxObjects => switch (this) {
    Difficulty.easy => 3,
    Difficulty.medium => 4,
    Difficulty.advanced => 5,
  };

  int get memoryChoiceCount => switch (this) {
    Difficulty.easy => 2,
    Difficulty.medium => 3,
    Difficulty.advanced => 3,
  };

  int get whatsMissingObjectCount => switch (this) {
    Difficulty.easy => 3,
    Difficulty.medium => 4,
    Difficulty.advanced => 6,
  };
}
