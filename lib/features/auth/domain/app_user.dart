/// The signed-in account, without any type of the auth package.
class AppUser {
  const AppUser({required this.id, this.email});

  final String id;
  final String? email;

  /// The part of the address before the `@`, used as a greeting.
  String get shortName => email?.split('@').first ?? '';

  @override
  bool operator ==(Object other) =>
      other is AppUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}
