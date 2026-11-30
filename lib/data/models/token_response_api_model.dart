import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_response_api_model.freezed.dart';
part 'token_response_api_model.g.dart';

/// API response DTO for `POST api-token-auth/`.
@freezed
abstract class TokenResponseApiModel with _$TokenResponseApiModel {
  const factory TokenResponseApiModel({
    required String token,
  }) = _TokenResponseApiModel;

  factory TokenResponseApiModel.fromJson(Map<String, dynamic> json) =>
      _$TokenResponseApiModelFromJson(json);
}
