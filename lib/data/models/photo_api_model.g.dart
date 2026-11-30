// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PhotoApiModel _$PhotoApiModelFromJson(Map<String, dynamic> json) =>
    _PhotoApiModel(
      pk: (json['pk'] as num).toInt(),
      title: json['title'] as String?,
      description: json['description'] as String?,
      createdDate: json['created_date'] == null
          ? null
          : DateTime.parse(json['created_date'] as String),
      geom: json['geom'],
      image: json['image'] as String?,
      thumbnail: json['thumbnail'] as String?,
      user: (json['user'] as num?)?.toInt(),
      album: (json['album'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PhotoApiModelToJson(_PhotoApiModel instance) =>
    <String, dynamic>{
      'pk': instance.pk,
      'title': instance.title,
      'description': instance.description,
      'created_date': instance.createdDate?.toIso8601String(),
      'geom': instance.geom,
      'image': instance.image,
      'thumbnail': instance.thumbnail,
      'user': instance.user,
      'album': instance.album,
    };
