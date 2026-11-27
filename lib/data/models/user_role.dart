/// Roles that sign in. The patient is a device mode, not a role.
enum UserRole {
  caregiver('caregiver'),
  doctor('doctor');

  const UserRole(this.id);

  final String id;

  static UserRole fromId(String id) {
    return UserRole.values.firstWhere(
      (UserRole value) => value.id == id,
      orElse: () => UserRole.caregiver,
    );
  }
}
