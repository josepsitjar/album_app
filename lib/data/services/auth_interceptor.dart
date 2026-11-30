import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';

/// Injects `Authorization: Token <key>` headers on protected endpoints and
/// clears the session if the server rejects the token with 401.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required SecureStorageService storageService,
    required VoidCallback onSessionExpired,
  })  : _storageService = storageService,
        _onSessionExpired = onSessionExpired;

  final SecureStorageService _storageService;
  final VoidCallback _onSessionExpired;

  bool _isLoginEndpoint(String path) {
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    return normalized == 'api-token-auth/' || normalized == 'api-token-auth';
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isLoginEndpoint(options.path)) {
      final authToken = await _storageService.readToken();
      if (authToken != null && authToken.token.isNotEmpty) {
        options.headers['Authorization'] = 'Token ${authToken.token}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !_isLoginEndpoint(err.requestOptions.path)) {
      await _storageService.clearToken();
      _onSessionExpired();
    }
    handler.next(err);
  }
}
