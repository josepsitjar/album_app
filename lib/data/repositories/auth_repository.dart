import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:keepyourphoto_app/data/services/auth_api_service.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/domain/models/user.dart';

/// Single source of truth for authentication state and user profile.
class AuthRepository extends ChangeNotifier {
  AuthRepository({
    required AuthApiService apiService,
    required SecureStorageService storageService,
    AsyncCallback? onSessionCleared,
  })  : _apiService = apiService,
        _storageService = storageService,
        _onSessionCleared = onSessionCleared;

  final AuthApiService _apiService;
  final SecureStorageService _storageService;
  final AsyncCallback? _onSessionCleared;

  User? _currentUser;
  User? get currentUser => _currentUser;

  bool _isInitializing = true;
  bool get isInitializing => _isInitializing;

  bool get isAuthenticated => _currentUser != null;

  /// Restores an existing session from secure storage at startup.
  Future<void> restoreSession() async {
    _isInitializing = true;
    notifyListeners();

    try {
      final authToken = await _storageService.readToken();
      if (authToken == null) {
        _currentUser = null;
        return;
      }

      final fallbackUsername = await _storageService.readUsername();
      final storedUserId = authToken.userId ?? await _storageService.readUserId();
      final userInfo = await _apiService.fetchUserInfo();
      _currentUser = userInfo
          .toDomain(fallbackName: fallbackUsername)
          .copyWith(id: storedUserId);
    } on AuthException {
      await _storageService.clearToken();
      await _clearSessionCaches();
      _currentUser = null;
    } catch (_) {
      _currentUser = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  /// Authenticates with DRF TokenAuthentication and loads the user profile.
  Future<User> login({
    required String username,
    required String password,
  }) async {
    final authToken = await _apiService.login(
      username: username,
      password: password,
    );
    await _storageService.saveToken(authToken);
    await _storageService.saveUsername(authToken.email ?? username);

    try {
      final userInfo = await _apiService.fetchUserInfo();
      final user = userInfo
          .toDomain(fallbackName: authToken.email ?? username)
          .copyWith(id: authToken.userId);
      _currentUser = user;
      _isInitializing = false;
      notifyListeners();
      return user;
    } catch (_) {
      await _storageService.clearToken();
      await _clearSessionCaches();
      _currentUser = null;
      notifyListeners();
      rethrow;
    }
  }

  /// Clears the stored token, caches, and resets the authenticated user.
  Future<void> logout() async {
    await _storageService.clearToken();
    await _clearSessionCaches();
    _currentUser = null;
    _isInitializing = false;
    notifyListeners();
  }

  /// Called by `AuthInterceptor` when the backend rejects the token with 401.
  void handleSessionExpired() {
    if (_currentUser == null && !_isInitializing) {
      return;
    }
    _currentUser = null;
    _isInitializing = false;
    unawaited(_clearSessionCaches());
    notifyListeners();
  }

  Future<void> _clearSessionCaches() async {
    try {
      await _onSessionCleared?.call();
    } catch (_) {
      // Cache cleanup failure must not block auth transitions.
    }
  }
}
