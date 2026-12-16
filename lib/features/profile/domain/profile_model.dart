enum UserRole { user, admin }

class ProfileModel {
  final String id;
  final String? name;
  final String email;
  final String? phone;
  final UserRole role;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  bool get isAdmin => role == UserRole.admin;

  bool get hasPhone => phone?.isNotEmpty ?? false;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      name: json['name'] as String?,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.user,
      ),
    );
  }
}
