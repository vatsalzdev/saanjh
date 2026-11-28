/// The only gender values collected at onboarding. Kept deliberately small.
enum UserGender {
  male('male'),
  female('female'),
  other('other');

  const UserGender(this.id);

  final String id;

  static UserGender fromId(String id) {
    return UserGender.values.firstWhere(
      (UserGender value) => value.id == id,
      orElse: () => UserGender.other,
    );
  }
}
