class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.roleLabel,
    required this.schoolId,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final String roleLabel;
  final int? schoolId;

  factory AppUser.fromLoginOrMeJson(Map<String, dynamic> data) {
    final user = (data['user'] is Map<String, dynamic>)
        ? data['user'] as Map<String, dynamic>
        : <String, dynamic>{};

    return AppUser(
      id: (user['id'] as num?)?.toInt() ?? 0,
      name: (user['name'] as String?) ?? '',
      email: (user['email'] as String?) ?? '',
      role: ((data['role'] as String?) ?? (user['role'] as String?) ?? '').trim(),
      roleLabel:
          ((data['role_label'] as String?) ?? (user['role_label'] as String?) ?? '').trim(),
      schoolId: ((data['school_id'] ?? user['school_id']) as num?)?.toInt(),
    );
  }
}
