/// Local-first sync state for a record.
enum SyncStatus {
  pending('pending'),
  synced('synced'),
  failed('failed');

  const SyncStatus(this.id);

  final String id;

  static SyncStatus fromId(String id) {
    return SyncStatus.values.firstWhere(
      (SyncStatus value) => value.id == id,
      orElse: () => SyncStatus.pending,
    );
  }
}
