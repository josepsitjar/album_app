/// Typed domain exceptions mapped from backend and transport errors.
sealed class AppException implements Exception {
  const AppException({this.message});

  final String? message;
}

/// Raised when credentials are rejected or the session has expired (401/403).
final class AuthException extends AppException {
  const AuthException({super.message, this.statusCode});

  final int? statusCode;
}

/// Raised on HTTP 400 Bad Request with DRF field/non-field validation details.
final class ValidationException extends AppException {
  const ValidationException({
    super.message,
    this.fieldErrors = const <String, List<String>>{},
    this.nonFieldErrors = const <String>[],
  });

  final Map<String, List<String>> fieldErrors;
  final List<String> nonFieldErrors;
}

/// Raised when a network timeout or connectivity failure occurs.
final class NetworkException extends AppException {
  const NetworkException({super.message});
}

/// Raised when the backend returns a 404 or 5xx error response.
final class ServerException extends AppException {
  const ServerException({super.message, this.statusCode});

  final int? statusCode;
}

/// Raised when the backend rejects a photo upload due to storage quota limits.
final class StorageQuotaException extends AppException {
  const StorageQuotaException({super.message});
}

/// Fallback exception for unexpected client or serialization failures.
final class UnknownAppException extends AppException {
  const UnknownAppException({super.message});
}
