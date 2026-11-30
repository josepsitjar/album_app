import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:keepyourphoto_app/domain/models/user.dart';

part 'user_info_api_model.freezed.dart';
part 'user_info_api_model.g.dart';

/// API response DTO for `GET userinfo/` matching Django `UserSerializer`.
@freezed
abstract class UserInfoApiModel with _$UserInfoApiModel {
  const UserInfoApiModel._();

  const factory UserInfoApiModel({
    String? email,
    String? birthDate,
    @Default(false) bool paid,
    num? contractedSize,
  }) = _UserInfoApiModel;

  factory UserInfoApiModel.fromJson(Map<String, dynamic> json) =>
      _$UserInfoApiModelFromJson(json);

  /// Maps the raw API model into a clean domain [User].
  User toDomain({String? fallbackName}) {
    return User(
      email: email,
      fallbackName: fallbackName,
      birthDate: birthDate,
      paid: paid,
      contractedSize: contractedSize?.toDouble(),
    );
  }
}
