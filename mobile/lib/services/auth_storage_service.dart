import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile/core/constants/storage_keys.dart';

class AuthStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(key: StorageKeys.authToken, value: token);
  }

  Future<String?> readToken() async {
    return _storage.read(key: StorageKeys.authToken);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: StorageKeys.authToken);
  }
}
