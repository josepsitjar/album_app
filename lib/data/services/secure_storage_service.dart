import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:keepyourphoto_app/domain/models/auth_token.dart';

/// Stateless wrapper around [FlutterSecureStorage] for DRF token persistence.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _authTokenKey = 'drf_auth_token';
  static const String _usernameKey = 'auth_username';
  static const String _userIdKey = 'auth_user_id';

  final FlutterSecureStorage _storage;

  Future<AuthToken?> readToken() async {
    final token = await _storage.read(key: _authTokenKey);
    if (token == null || token.isEmpty) {
      return null;
    }
    final userId = await readUserId();
    final email = await readUsername();
    return AuthToken(token: token, userId: userId, email: email);
  }

  Future<void> saveToken(AuthToken authToken) async {
    await _storage.write(key: _authTokenKey, value: authToken.token);
    if (authToken.userId != null) {
      await saveUserId(authToken.userId!);
    }
    if (authToken.email != null && authToken.email!.isNotEmpty) {
      await saveUsername(authToken.email!);
    }
  }

  Future<String?> readUsername() async {
    final username = await _storage.read(key: _usernameKey);
    if (username == null || username.isEmpty) {
      return null;
    }
    return username;
  }

  Future<void> saveUsername(String username) async {
    await _storage.write(key: _usernameKey, value: username);
  }

  Future<int?> readUserId() async {
    final raw = await _storage.read(key: _userIdKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return int.tryParse(raw);
  }

  Future<void> saveUserId(int userId) async {
    await _storage.write(key: _userIdKey, value: userId.toString());
  }

  Future<void> clearToken() async {
    await Future.wait([
      _storage.delete(key: _authTokenKey),
      _storage.delete(key: _usernameKey),
      _storage.delete(key: _userIdKey),
    ]);
  }
}
