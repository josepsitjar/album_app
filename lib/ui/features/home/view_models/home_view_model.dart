import 'package:flutter/foundation.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/domain/models/album.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';

/// ViewModel for the authenticated home screen displaying the album grid.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required AuthRepository authRepository,
    required AlbumRepository albumRepository,
    PhotoRepository? photoRepository,
  })  : _authRepository = authRepository,
        _albumRepository = albumRepository,
        _photoRepository = photoRepository {
    _authRepository.addListener(_onAuthChanged);
    _albumRepository.addListener(_onAlbumsUpdated);
  }

  final AuthRepository _authRepository;
  final AlbumRepository _albumRepository;
  final PhotoRepository? _photoRepository;

  List<Album> _albums = const <Album>[];
  List<Album> get albums => _albums;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isCreating = false;
  bool get isCreating => _isCreating;

  AppException? _error;
  AppException? get error => _error;

  String get userDisplayName => _authRepository.currentUser?.displayName ?? '';

  Future<void> loadAlbums({bool refresh = false}) async {
    if (!_authRepository.isAuthenticated) {
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _albums = await _albumRepository.getAlbums(
        userId: _authRepository.currentUser?.id,
        forceRefresh: refresh,
      );
    } on AppException catch (error) {
      _error = error;
    } catch (error) {
      _error = UnknownAppException(message: error.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AppException?> createAlbum({
    required String title,
    required String description,
    String? imagePath,
  }) async {
    if (_isCreating) return null;

    _isCreating = true;
    notifyListeners();

    try {
      final resolvedUserId = _authRepository.currentUser?.id ??
          _albums.map((album) => album.userId).whereType<int>().firstOrNull;

      await _albumRepository.createAlbum(
        title: title.trim(),
        description: description.trim(),
        userId: resolvedUserId,
        imagePath: imagePath,
      );
      _albums = await _albumRepository.getAlbums(
        userId: resolvedUserId,
      );
      _error = null;
      return null;
    } on AppException catch (error) {
      return error;
    } catch (error) {
      return UnknownAppException(message: error.toString());
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  /// Refreshes albums silently when cached signed cover URLs expire.
  Future<void> refreshIfExpired() async {
    if (!_authRepository.isAuthenticated || _isLoading) {
      return;
    }
    try {
      await _albumRepository.refreshIfExpired(
        userId: _authRepository.currentUser?.id,
      );
    } catch (_) {
      // Silent background refresh must not disrupt visible content.
    }
  }

  Future<void> logout() async {
    _albumRepository.clear();
    _photoRepository?.clear();
    _albums = const <Album>[];
    await _authRepository.logout();
  }

  void _onAlbumsUpdated() {
    if (!_authRepository.isAuthenticated) {
      return;
    }
    _albums = _albumRepository.cachedAlbums;
    notifyListeners();
  }

  void _onAuthChanged() {
    if (!_authRepository.isAuthenticated) {
      _albumRepository.clear();
      _photoRepository?.clear();
      _albums = const <Album>[];
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _albumRepository.removeListener(_onAlbumsUpdated);
    _authRepository.removeListener(_onAuthChanged);
    super.dispose();
  }
}
