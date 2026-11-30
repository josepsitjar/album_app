import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:keepyourphoto_app/domain/models/photo.dart';

part 'paginated_photos.freezed.dart';

/// Paginated collection of [Photo] items returned by the repository.
@freezed
abstract class PaginatedPhotos with _$PaginatedPhotos {
  const PaginatedPhotos._();

  const factory PaginatedPhotos({
    @Default(<Photo>[]) List<Photo> items,
    @Default(0) int totalCount,
    String? nextUrl,
  }) = _PaginatedPhotos;

  bool get hasMore => nextUrl != null && nextUrl!.isNotEmpty;
}
