import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo.freezed.dart';

/// Clean immutable domain model representing a user's photo.
@freezed
abstract class Photo with _$Photo {
  const Photo._();

  const factory Photo({
    required int id,
    String? title,
    String? description,
    DateTime? createdDate,
    String? imageUrl,
    String? thumbnailUrl,
    int? albumId,
    int? userId,
    double? latitude,
    double? longitude,
  }) = _Photo;

  /// Best image URL for grid thumbnails, falling back to full image.
  String? get gridImageUrl =>
      (thumbnailUrl != null && thumbnailUrl!.isNotEmpty)
          ? thumbnailUrl
          : imageUrl;

  /// Best image URL for full-screen viewing, falling back to thumbnail.
  String? get fullImageUrl =>
      (imageUrl != null && imageUrl!.isNotEmpty) ? imageUrl : thumbnailUrl;
}
