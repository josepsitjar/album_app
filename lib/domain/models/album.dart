import 'package:freezed_annotation/freezed_annotation.dart';

part 'album.freezed.dart';

/// Clean immutable domain model representing a photo album.
@freezed
abstract class Album with _$Album {
  const factory Album({
    required int id,
    required String title,
    String? description,
    String? imageUrl,
    int? userId,
    @Default(<int>[]) List<int> photoIds,
  }) = _Album;
}
