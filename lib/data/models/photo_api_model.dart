import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:keepyourphoto_app/data/models/url_resolver.dart';
import 'package:keepyourphoto_app/domain/models/photo.dart';

part 'photo_api_model.freezed.dart';
part 'photo_api_model.g.dart';

/// API response DTO matching Django `PhotoSerializer`.
@freezed
abstract class PhotoApiModel with _$PhotoApiModel {
  const PhotoApiModel._();

  const factory PhotoApiModel({
    required int pk,
    String? title,
    String? description,
    DateTime? createdDate,
    Object? geom,
    String? image,
    String? thumbnail,
    int? user,
    int? album,
  }) = _PhotoApiModel;

  factory PhotoApiModel.fromJson(Map<String, dynamic> json) =>
      _$PhotoApiModelFromJson(json);

  /// Maps this API model into a clean domain [Photo].
  Photo toDomain({required String baseUrl}) {
    double? latitude;
    double? longitude;
    if (geom case {
      'type': 'Point',
      'coordinates': [num lon, num lat, ...],
    }) {
      longitude = lon.toDouble();
      latitude = lat.toDouble();
    }

    return Photo(
      id: pk,
      title: title,
      description: description,
      createdDate: createdDate,
      imageUrl: resolveApiUrl(image, baseUrl: baseUrl),
      thumbnailUrl: resolveApiUrl(thumbnail, baseUrl: baseUrl),
      albumId: album,
      userId: user,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
