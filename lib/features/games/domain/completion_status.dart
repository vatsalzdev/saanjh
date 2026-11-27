/// How a session ended. There is no "failed" state: taking a break is always
/// allowed and is recorded as [exitedEarly] without penalty.
enum CompletionStatus {
  completed('completed'),
  exitedEarly('exited_early'),
  abandoned('abandoned');

  const CompletionStatus(this.id);

  final String id;

  static CompletionStatus fromId(String id) {
    return CompletionStatus.values.firstWhere(
      (CompletionStatus value) => value.id == id,
      orElse: () => CompletionStatus.abandoned,
    );
  }
}
