import 'package:dio/dio.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';

/// Maps [DioException] responses into typed domain [AppException] instances.
AppException mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return NetworkException(message: error.message);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      if (error.response == null) {
        return NetworkException(message: error.message);
      }
    case DioExceptionType.badResponse:
      break;
  }

  final response = error.response;
  final statusCode = response?.statusCode;
  final data = response?.data;

  if (statusCode == 400) {
    return _parseValidationException(data);
  }
  if (statusCode == 401 || statusCode == 403) {
    return AuthException(
      statusCode: statusCode,
      message: _extractDetail(data),
    );
  }
  if (statusCode != null && statusCode >= 404) {
    return ServerException(
      statusCode: statusCode,
      message: _extractDetail(data),
    );
  }
  return UnknownAppException(message: error.message);
}

ValidationException _parseValidationException(dynamic data) {
  if (data is! Map<String, dynamic>) {
    return const ValidationException();
  }

  final fieldErrors = <String, List<String>>{};
  final nonFieldErrors = <String>[];
  String? detail;

  for (final entry in data.entries) {
    final messages = _toStringList(entry.value);
    if (entry.key == 'detail' && messages.isNotEmpty) {
      detail = messages.join(' ');
    } else if (entry.key == 'non_field_errors') {
      nonFieldErrors.addAll(messages);
    } else if (messages.isNotEmpty) {
      fieldErrors[entry.key] = messages;
    }
  }

  return ValidationException(
    message: detail ??
        (nonFieldErrors.isNotEmpty ? nonFieldErrors.join(' ') : null),
    fieldErrors: fieldErrors,
    nonFieldErrors: nonFieldErrors,
  );
}

String? _extractDetail(dynamic data) {
  if (data is Map<String, dynamic>) {
    final detail = data['detail'];
    if (detail is String && detail.isNotEmpty) {
      return detail;
    }
  }
  return null;
}

List<String> _toStringList(dynamic value) {
  if (value is String) {
    return <String>[value];
  }
  if (value is List<dynamic>) {
    return value.whereType<String>().toList(growable: false);
  }
  return const <String>[];
}
