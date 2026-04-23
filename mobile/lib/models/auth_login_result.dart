import 'package:mobile/models/app_user.dart';

class AuthLoginResult {
  const AuthLoginResult({
    required this.token,
    required this.user,
  });

  final String token;
  final AppUser user;

  factory AuthLoginResult.fromJson(Map<String, dynamic> json) {
    final role = (json['role'] as String? ?? '').trim();
    final schoolId = (json['school_id'] as num?)?.toInt();

    return AuthLoginResult(
      token: (json['token'] as String?) ?? '',
      user: AppUser(
        id: 0,
        name: '',
        email: '',
        role: role,
        roleLabel: role,
        schoolId: schoolId,
      ),
    );
  }
}
