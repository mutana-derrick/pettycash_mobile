class AuthUser {
  final int id;
  final int companyId;
  final int? departmentId;
  final String firstName;
  final String lastName;
  final String fullName;
  final String username;
  final String? email;
  final String role;
  final bool mustChangePassword;
  final bool isActive;

  const AuthUser({
    required this.id,
    required this.companyId,
    required this.departmentId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.username,
    required this.email,
    required this.role,
    required this.mustChangePassword,
    required this.isActive,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as int,
      companyId: json['company_id'] as int,
      departmentId: json['department_id'] as int?,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      fullName: json['full_name'] as String,
      username: json['username'] as String,
      email: json['email'] as String?,
      role: json['role'] as String,
      mustChangePassword: json['must_change_password'] as bool,
      isActive: json['is_active'] as bool,
    );
  }
}