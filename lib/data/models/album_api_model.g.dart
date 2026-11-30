// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AlbumApiModel _$AlbumApiModelFromJson(Map<String, dynamic> json) =>
    _AlbumApiModel(
      pk: (json['pk'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      user: (json['user'] as num?)?.toInt(),
      photos:
          (json['photos'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
    );

Map<String, dynamic> _$AlbumApiModelToJson(_AlbumApiModel instance) =>
    <String, dynamic>{
      'pk': instance.pk,
      'title': instance.title,
      'description': instance.description,
      'image': instance.image,
      'user': instance.user,
      'photos': instance.photos,
    };
