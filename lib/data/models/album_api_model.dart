import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:keepyourphoto_app/data/models/url_resolver.dart';
import 'package:keepyourphoto_app/domain/models/album.dart';

part 'album_api_model.freezed.dart';
part 'album_api_model.g.dart';

/// API response DTO for `GET albums/` and `POST albums/` matching Django `AlbumSerializer`.
@freezed
abstract class AlbumApiModel with _$AlbumApiModel {
  const AlbumApiModel._();

  const factory AlbumApiModel({
    required int pk,
    required String title,
    String? description,
    String? image,
    int? user,
    @Default(<int>[]) List<int> photos,
  }) = _AlbumApiModel;

  factory AlbumApiModel.fromJson(Map<String, dynamic> json) =>
      _$AlbumApiModelFromJson(json);

  /// Maps this API model into a clean domain [Album].
  Album toDomain({required String baseUrl}) {
    return Album(
      id: pk,
      title: title,
      description: description,
      imageUrl: resolveApiUrl(image, baseUrl: baseUrl),
      userId: user,
      photoIds: photos,
    );
  }
}
