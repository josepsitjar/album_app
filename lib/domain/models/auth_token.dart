import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_token.freezed.dart';

/// Immutable DRF authentication session data returned during login.
@freezed
abstract class AuthToken with _$AuthToken {
  const factory AuthToken({
    required String token,
    int? userId,
    String? email,
  }) = _AuthToken;
}
