import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/signed_url_helper.dart';

/// Coordinates single-flight refreshes of expired CloudFront/S3 signed image
/// URLs across repositories when cache misses happen on aged screens.
class SignedUrlRefreshCoordinator {
  SignedUrlRefreshCoordinator({
    required AuthRepository authRepository,
    required AlbumRepository albumRepository,
    required PhotoRepository photoRepository,
    Duration failureCooldown = defaultFailureCooldown,
    DateTime Function()? now,
  })  : _authRepository = authRepository,
        _albumRepository = albumRepository,
        _photoRepository = photoRepository,
        _failureCooldown = failureCooldown,
        _now = now ?? DateTime.now;

  static const Duration defaultFailureCooldown = Duration(seconds: 15);

  final AuthRepository _authRepository;
  final AlbumRepository _albumRepository;
  final PhotoRepository _photoRepository;
  final Duration _failureCooldown;
  final DateTime Function() _now;

  final Map<String, Future<void>> _inFlightByScope = <String, Future<void>>{};
  final Map<String, DateTime> _lastFailureByScope = <String, DateTime>{};

  Future<String?> resolveFreshUrl(String expiredUrl) async {
    if (!_authRepository.isAuthenticated) {
      return null;
    }

    final stableKey = stableImageCacheKey(expiredUrl);
    final userId = _authRepository.currentUser?.id;

    final albumId = _photoRepository.findAlbumIdForStableUrl(stableKey);
    if (albumId != null) {
      final scope = 'photo_album_$albumId';
      await _runSingleFlight(
        scope,
        () => _photoRepository.refreshLoadedAlbumPages(
          albumId: albumId,
          userId: userId,
        ),
      );
      final freshUrl = _photoRepository.resolveCachedPhotoUrl(
        albumId,
        stableKey,
      );
      if (freshUrl != null &&
          !isSignedUrlExpiredOrExpiring(freshUrl, now: _now())) {
        return freshUrl;
      }
      return null;
    }

    if (_albumRepository.containsStableCoverKey(stableKey)) {
      const scope = 'albums';
      await _runSingleFlight(
        scope,
        () => _albumRepository.getAlbums(userId: userId, forceRefresh: true),
      );
      final freshUrl = _albumRepository.resolveCachedCoverUrl(stableKey);
      if (freshUrl != null &&
          !isSignedUrlExpiredOrExpiring(freshUrl, now: _now())) {
        return freshUrl;
      }
    }

    return null;
  }

  Future<void> _runSingleFlight(
    String scope,
    Future<void> Function() task,
  ) async {
    final existing = _inFlightByScope[scope];
    if (existing != null) {
      await existing;
      return;
    }

    final lastFailure = _lastFailureByScope[scope];
    if (lastFailure != null &&
        _now().difference(lastFailure) < _failureCooldown) {
      return;
    }

    final future = () async {
      try {
        await task();
        _lastFailureByScope.remove(scope);
      } catch (_) {
        _lastFailureByScope[scope] = _now();
      } finally {
        _inFlightByScope.remove(scope);
      }
    }();

    _inFlightByScope[scope] = future;
    await future;
  }
}
