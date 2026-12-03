class UserModel {
  final int id;
  final String name;
  final String email;
  final String? avatar;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'],
      role: json['role'] ?? 'user',
    );
  }

  bool get isSuperAdmin => role == 'super_admin';
  bool get isProfessor => role == 'professor';
  bool get canUseNeuroBot => isSuperAdmin || isProfessor;
}