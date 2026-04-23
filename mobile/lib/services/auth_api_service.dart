import 'package:flutter/foundation.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/models/auth_login_result.dart';
import 'package:mobile/services/api_client.dart';

class AuthApiService {
  const AuthApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<AuthLoginResult> login({
    required String email,
    required String password,
  }) async {
    if (kDebugMode) {
      debugPrint('[AuthApiService] Sending login request for ${email.trim()}');
    }

    final json = await _apiClient.post(
      '/login',
      body: <String, dynamic>{
        'email': email.trim(),
        'password': password,
        'device_name': 'flutter-mobile',
      },
    );

    if (kDebugMode) {
      debugPrint(
        '[AuthApiService] Login response parsed fields: '
        'token=${(json['token'] as String?)?.isNotEmpty == true}, '
        'role=${json['role']} '
        'school_id=${json['school_id']}',
      );
    }

    return AuthLoginResult.fromJson(json);
  }

  Future<AppUser> me({required String token}) async {
    final json = await _apiClient.get('/me', token: token);
    return AppUser.fromLoginOrMeJson(json);
  }

  Future<void> logout({required String token}) async {
    await _apiClient.post('/logout', token: token);
  }
}
