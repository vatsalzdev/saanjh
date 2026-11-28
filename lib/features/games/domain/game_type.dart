/// The five activities. IDs are stored in the database and compared in game
/// logic; display text always comes from `AppLocalizations`.
enum GameType {
  memoryRecall('memory_recall'),
  whoIsThis('who_is_this'),
  whatsMissing('whats_missing'),
  whereDoesItBelong('where_does_it_belong'),
  oddOneOut('odd_one_out');

  const GameType(this.id);

  final String id;

  static GameType? tryFromId(String? id) {
    for (final GameType value in GameType.values) {
      if (value.id == id) {
        return value;
      }
    }
    return null;
  }

  static GameType fromId(String id) {
    return tryFromId(id) ?? GameType.memoryRecall;
  }
}
