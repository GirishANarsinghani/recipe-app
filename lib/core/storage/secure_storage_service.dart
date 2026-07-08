import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:recipe/core/constants/storage_constants.dart';

/// Wraps [FlutterSecureStorage] so tokens & user session data never
/// touch plain SharedPreferences.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService(this._storage);

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await Future.wait([
      _storage.write(key: StorageConstants.accessToken, value: accessToken),
      _storage.write(key: StorageConstants.refreshToken, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() => _storage.read(key: StorageConstants.accessToken);

  Future<String?> getRefreshToken() => _storage.read(key: StorageConstants.refreshToken);

  Future<void> saveUser(String userJson) =>
      _storage.write(key: StorageConstants.cachedUser, value: userJson);

  Future<String?> getUser() => _storage.read(key: StorageConstants.cachedUser);

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: StorageConstants.accessToken),
      _storage.delete(key: StorageConstants.refreshToken),
      _storage.delete(key: StorageConstants.cachedUser),
    ]);
  }

  Future<bool> hasSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
