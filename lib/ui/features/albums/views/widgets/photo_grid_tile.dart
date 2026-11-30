import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:keepyourphoto_app/data/services/authenticated_cache_manager.dart';
import 'package:keepyourphoto_app/domain/models/photo.dart';

/// Square photo thumbnail tile inside an album's infinite scroll grid.
class PhotoGridTile extends StatelessWidget {
  const PhotoGridTile({
    super.key,
    required this.photo,
    required this.onTap,
    this.cacheManager,
  });

  final Photo photo;
  final VoidCallback onTap;
  final BaseCacheManager? cacheManager;

  @override
  Widget build(BuildContext context) {
    final imageUrl = photo.gridImageUrl;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: photo.title ?? '#${photo.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Material(
          color: colorScheme.surfaceContainerHighest,
          child: InkWell(
            key: Key('photo_tile_${photo.id}'),
            onTap: onTap,
            child: Hero(
              tag: 'album_photo_${photo.id}',
              child: hasImage
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      cacheKey: stableImageCacheKey(imageUrl),
                      cacheManager: cacheManager,
                      fit: BoxFit.cover,
                      // Provide only one RAM cache dimension so Flutter preserves aspect ratio.
                      memCacheWidth: 400,
                      placeholder: (context, url) => ColoredBox(
                        color: colorScheme.surfaceContainerHighest,
                      ),
                      errorWidget: (context, url, error) => Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.image_outlined,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
