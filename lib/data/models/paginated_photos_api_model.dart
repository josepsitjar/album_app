import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:keepyourphoto_app/data/models/photo_api_model.dart';

part 'paginated_photos_api_model.freezed.dart';
part 'paginated_photos_api_model.g.dart';

/// Standard DRF paginated response DTO for `GET photos/`.
@freezed
abstract class PaginatedPhotosApiModel with _$PaginatedPhotosApiModel {
  const factory PaginatedPhotosApiModel({
    required int count,
    String? next,
    String? previous,
    @Default(<PhotoApiModel>[]) List<PhotoApiModel> results,
  }) = _PaginatedPhotosApiModel;

  factory PaginatedPhotosApiModel.fromJson(Map<String, dynamic> json) =>
      _$PaginatedPhotosApiModelFromJson(json);
}
