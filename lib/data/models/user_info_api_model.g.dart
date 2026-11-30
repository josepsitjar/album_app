// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_info_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserInfoApiModel _$UserInfoApiModelFromJson(Map<String, dynamic> json) =>
    _UserInfoApiModel(
      email: json['email'] as String?,
      birthDate: json['birth_date'] as String?,
      paid: json['paid'] as bool? ?? false,
      contractedSize: json['contracted_size'] as num?,
    );

Map<String, dynamic> _$UserInfoApiModelToJson(_UserInfoApiModel instance) =>
    <String, dynamic>{
      'email': instance.email,
      'birth_date': instance.birthDate,
      'paid': instance.paid,
      'contracted_size': instance.contractedSize,
    };
