// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_photos_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaginatedPhotosApiModel _$PaginatedPhotosApiModelFromJson(
  Map<String, dynamic> json,
) => _PaginatedPhotosApiModel(
  count: (json['count'] as num).toInt(),
  next: json['next'] as String?,
  previous: json['previous'] as String?,
  results:
      (json['results'] as List<dynamic>?)
          ?.map((e) => PhotoApiModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PhotoApiModel>[],
);

Map<String, dynamic> _$PaginatedPhotosApiModelToJson(
  _PaginatedPhotosApiModel instance,
) => <String, dynamic>{
  'count': instance.count,
  'next': instance.next,
  'previous': instance.previous,
  'results': instance.results,
};
