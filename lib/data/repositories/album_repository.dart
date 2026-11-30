import 'package:flutter/foundation.dart';
import 'package:keepyourphoto_app/data/services/album_api_service.dart';
import 'package:keepyourphoto_app/data/services/signed_url_helper.dart';
import 'package:keepyourphoto_app/domain/models/album.dart';
import 'package:keepyourphoto_app/ui/core/config/app_config.dart';

/// Single source of truth for the authenticated user's albums.
class AlbumRepository extends ChangeNotifier {
  AlbumRepository({
    required AlbumApiService apiService,
    String? baseUrl,
    Duration cacheTtl = defaultCacheTtl,
    DateTime Function()? now,
  })  : _apiService = apiService,
        _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
        _cacheTtl = cacheTtl,
        _now = now ?? DateTime.now;

  /// CloudFront signed URLs expire after ~10 minutes, so refresh album metadata
  /// automatically before signed cover URLs expire.
  static const Duration defaultCacheTtl = Duration(minutes: 8);

  final AlbumApiService _apiService;
  final String _baseUrl;
  final Duration _cacheTtl;
  final DateTime Function() _now;

  List<Album>? _cachedAlbums;
  DateTime? _lastFetchedAt;

  List<Album> get cachedAlbums => _cachedAlbums ?? const <Album>[];

  bool get isCacheExpired {
    final albums = _cachedAlbums;
    final fetchedAt = _lastFetchedAt;
    if (albums == null || fetchedAt == null) {
      return true;
    }
    final currentTime = _now();
    if (currentTime.difference(fetchedAt) >= _cacheTtl) {
      return true;
    }
    return albums.any(
      (album) =>
          album.imageUrl != null &&
          album.imageUrl!.isNotEmpty &&
          isSignedUrlExpiredOrExpiring(album.imageUrl!, now: currentTime),
    );
  }

  Future<List<Album>> getAlbums({
    int? userId,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedAlbums != null && !isCacheExpired) {
      return _cachedAlbums!;
    }

    final apiModels = await _apiService.fetchAlbums(userId: userId);
    _cachedAlbums = List<Album>.unmodifiable(
      apiModels.map((model) => model.toDomain(baseUrl: _baseUrl)),
    );
    _lastFetchedAt = _now();
    notifyListeners();
    return _cachedAlbums!;
  }

  /// Refreshes cached albums silently if TTL or any signed cover URL expired.
  Future<void> refreshIfExpired({int? userId}) async {
    if (_cachedAlbums == null || !isCacheExpired) {
      return;
    }
    await getAlbums(userId: userId, forceRefresh: true);
  }

  bool containsStableCoverKey(String stableKey) {
    final albums = _cachedAlbums;
    if (albums == null) {
      return false;
    }
    return albums.any(
      (album) =>
          album.imageUrl != null &&
          album.imageUrl!.isNotEmpty &&
          stableImageCacheKey(album.imageUrl!) == stableKey,
    );
  }

  String? resolveCachedCoverUrl(String stableKey) {
    final albums = _cachedAlbums;
    if (albums == null) {
      return null;
    }
    for (final album in albums) {
      final url = album.imageUrl;
      if (url != null &&
          url.isNotEmpty &&
          stableImageCacheKey(url) == stableKey) {
        return url;
      }
    }
    return null;
  }

  Future<String?> refreshAndResolveCoverUrl(
    String stableKey, {
    int? userId,
  }) async {
    await getAlbums(userId: userId, forceRefresh: true);
    return resolveCachedCoverUrl(stableKey);
  }

  Future<Album> createAlbum({
    required String title,
    required String description,
    int? userId,
    String? imagePath,
  }) async {
    final created = await _apiService.createAlbum(
      title: title,
      description: description,
      userId: userId,
      imagePath: imagePath,
    );
    final domainAlbum = created.toDomain(baseUrl: _baseUrl);
    _cachedAlbums = List<Album>.unmodifiable(<Album>[
      ...?_cachedAlbums,
      domainAlbum,
    ]);
    notifyListeners();
    return domainAlbum;
  }

  void clear() {
    _cachedAlbums = null;
    _lastFetchedAt = null;
    notifyListeners();
  }
}
