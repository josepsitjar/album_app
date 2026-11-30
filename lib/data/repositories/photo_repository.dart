import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:keepyourphoto_app/data/models/paginated_photos_api_model.dart';
import 'package:keepyourphoto_app/data/services/photo_api_service.dart';
import 'package:keepyourphoto_app/data/services/signed_url_helper.dart';
import 'package:keepyourphoto_app/domain/models/paginated_photos.dart';
import 'package:keepyourphoto_app/domain/models/photo.dart';
import 'package:keepyourphoto_app/ui/core/config/app_config.dart';

/// Single source of truth for paginated album photos and photo uploads.
class PhotoRepository extends ChangeNotifier {
  PhotoRepository({
    required PhotoApiService apiService,
    String? baseUrl,
    Duration cacheTtl = defaultCacheTtl,
    DateTime Function()? now,
  })  : _apiService = apiService,
        _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
        _cacheTtl = cacheTtl,
        _now = now ?? DateTime.now;

  /// Refresh album pages before CloudFront signed image URLs expire (~10 min).
  static const Duration defaultCacheTtl = Duration(minutes: 8);

  final PhotoApiService _apiService;
  final String _baseUrl;
  final Duration _cacheTtl;
  final DateTime Function() _now;

  final Map<int, PaginatedPhotos> _albumCache = <int, PaginatedPhotos>{};
  final Map<int, DateTime> _albumFetchedAt = <int, DateTime>{};
  final Map<int, int> _albumPageCount = <int, int>{};

  /// Returns the currently held album photos without checking expiration.
  PaginatedPhotos? peekAlbumPhotos(int albumId) => _albumCache[albumId];

  PaginatedPhotos? getCachedAlbumPhotos(int albumId) {
    if (isAlbumExpired(albumId)) {
      return null;
    }
    return _albumCache[albumId];
  }

  bool isAlbumExpired(int albumId) {
    final cached = _albumCache[albumId];
    final fetchedAt = _albumFetchedAt[albumId];
    if (cached == null || fetchedAt == null) {
      return true;
    }
    final currentTime = _now();
    if (currentTime.difference(fetchedAt) >= _cacheTtl) {
      return true;
    }
    return cached.items.any((photo) {
      final fullUrl = photo.fullImageUrl;
      final gridUrl = photo.gridImageUrl;
      return (fullUrl != null &&
              fullUrl.isNotEmpty &&
              isSignedUrlExpiredOrExpiring(fullUrl, now: currentTime)) ||
          (gridUrl != null &&
              gridUrl.isNotEmpty &&
              isSignedUrlExpiredOrExpiring(gridUrl, now: currentTime));
    });
  }

  Future<PaginatedPhotos> getAlbumPhotos({
    required int albumId,
    int? userId,
    bool forceRefresh = false,
  }) async {
    final cached = _albumCache[albumId];
    if (!forceRefresh && cached != null && !isAlbumExpired(albumId)) {
      return cached;
    }

    final pageDto = await _apiService.fetchAlbumPhotos(
      albumId: albumId,
      userId: userId,
      page: 1,
    );
    final mapped = _toDomainPage(pageDto);
    _albumCache[albumId] = mapped;
    _albumFetchedAt[albumId] = _now();
    _albumPageCount[albumId] = 1;
    notifyListeners();
    return mapped;
  }

  Future<PaginatedPhotos> loadMoreAlbumPhotos({required int albumId}) async {
    final current = _albumCache[albumId];
    if (current == null || !current.hasMore) {
      return current ?? const PaginatedPhotos();
    }

    final nextDto = await _apiService.fetchNextPage(current.nextUrl!);
    final nextPage = _toDomainPage(nextDto);

    final seenIds = <int>{for (final photo in current.items) photo.id};
    final combinedItems = <Photo>[
      ...current.items,
      for (final photo in nextPage.items)
        if (seenIds.add(photo.id)) photo,
    ];

    final updated = PaginatedPhotos(
      items: List<Photo>.unmodifiable(combinedItems),
      totalCount: nextPage.totalCount,
      nextUrl: nextPage.nextUrl,
    );
    _albumCache[albumId] = updated;
    _albumPageCount[albumId] = (_albumPageCount[albumId] ?? 1) + 1;
    notifyListeners();
    return updated;
  }

  /// Re-fetches all currently loaded pages for [albumId] so signed URLs are
  /// renewed across the user's current scroll position.
  Future<PaginatedPhotos> refreshLoadedAlbumPages({
    required int albumId,
    int? userId,
  }) async {
    final targetPages = math.max(1, _albumPageCount[albumId] ?? 1);
    final firstDto = await _apiService.fetchAlbumPhotos(
      albumId: albumId,
      userId: userId,
      page: 1,
    );
    var combined = _toDomainPage(firstDto);
    var fetchedPages = 1;

    while (fetchedPages < targetPages && combined.hasMore) {
      final nextDto = await _apiService.fetchNextPage(combined.nextUrl!);
      final nextPage = _toDomainPage(nextDto);
      final seenIds = <int>{for (final photo in combined.items) photo.id};
      combined = PaginatedPhotos(
        items: List<Photo>.unmodifiable(<Photo>[
          ...combined.items,
          for (final photo in nextPage.items)
            if (seenIds.add(photo.id)) photo,
        ]),
        totalCount: nextPage.totalCount,
        nextUrl: nextPage.nextUrl,
      );
      fetchedPages++;
    }

    _albumCache[albumId] = combined;
    _albumFetchedAt[albumId] = _now();
    _albumPageCount[albumId] = fetchedPages;
    notifyListeners();
    return combined;
  }

  int? findAlbumIdForStableUrl(String stableKey) {
    for (final entry in _albumCache.entries) {
      for (final photo in entry.value.items) {
        if (_matchesPhotoStableUrl(photo, stableKey)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  String? resolveCachedPhotoUrl(int albumId, String stableKey) {
    final page = _albumCache[albumId];
    if (page == null) {
      return null;
    }
    for (final photo in page.items) {
      if (photo.imageUrl != null &&
          photo.imageUrl!.isNotEmpty &&
          stableImageCacheKey(photo.imageUrl!) == stableKey) {
        return photo.imageUrl;
      }
      if (photo.thumbnailUrl != null &&
          photo.thumbnailUrl!.isNotEmpty &&
          stableImageCacheKey(photo.thumbnailUrl!) == stableKey) {
        return photo.thumbnailUrl;
      }
    }
    return null;
  }

  Future<String?> refreshAndResolvePhotoUrl(
    int albumId,
    String stableKey, {
    int? userId,
  }) async {
    await refreshLoadedAlbumPages(albumId: albumId, userId: userId);
    return resolveCachedPhotoUrl(albumId, stableKey);
  }

  /// Refreshes any cached album whose TTL or signed image URLs expired.
  Future<void> refreshLoadedAlbumsIfExpired({int? userId}) async {
    final albumIds = List<int>.from(_albumCache.keys);
    for (final albumId in albumIds) {
      if (isAlbumExpired(albumId)) {
        await refreshLoadedAlbumPages(albumId: albumId, userId: userId);
      }
    }
  }

  Future<Photo> uploadPhoto({
    required int albumId,
    required String albumTitle,
    required String filePath,
    required String fileName,
    required String description,
  }) async {
    final dto = await _apiService.uploadPhoto(
      filePath: filePath,
      fileName: fileName,
      albumTitle: albumTitle,
      description: description,
    );
    // Invalidate cached pages for this album so next open fetches fresh results.
    _albumCache.remove(albumId);
    _albumFetchedAt.remove(albumId);
    _albumPageCount.remove(albumId);
    notifyListeners();
    return dto.toDomain(baseUrl: _baseUrl);
  }

  bool _matchesPhotoStableUrl(Photo photo, String stableKey) {
    final imageUrl = photo.imageUrl;
    if (imageUrl != null &&
        imageUrl.isNotEmpty &&
        stableImageCacheKey(imageUrl) == stableKey) {
      return true;
    }
    final thumbUrl = photo.thumbnailUrl;
    if (thumbUrl != null &&
        thumbUrl.isNotEmpty &&
        stableImageCacheKey(thumbUrl) == stableKey) {
      return true;
    }
    return false;
  }

  PaginatedPhotos _toDomainPage(PaginatedPhotosApiModel dto) {
    return PaginatedPhotos(
      items: List<Photo>.unmodifiable(
        dto.results.map((item) => item.toDomain(baseUrl: _baseUrl)),
      ),
      totalCount: dto.count,
      nextUrl: dto.next,
    );
  }

  void clear() {
    _albumCache.clear();
    _albumFetchedAt.clear();
    _albumPageCount.clear();
    notifyListeners();
  }
}
