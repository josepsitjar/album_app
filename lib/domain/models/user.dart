import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

/// Authenticated user domain entity mapped from `/userinfo/` and login payload.
@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    int? id,
    String? email,
    String? fallbackName,
    String? birthDate,
    @Default(false) bool paid,
    double? contractedSize,
  }) = _User;

  /// Name displayed in the authenticated application header.
  String get displayName {
    final trimmedEmail = email?.trim();
    if (trimmedEmail != null && trimmedEmail.isNotEmpty) {
      return trimmedEmail;
    }
    final trimmedFallback = fallbackName?.trim();
    if (trimmedFallback != null && trimmedFallback.isNotEmpty) {
      return trimmedFallback;
    }
    return 'KeepYourPhoto';
  }
}
