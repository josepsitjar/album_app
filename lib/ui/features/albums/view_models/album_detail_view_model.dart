import 'package:flutter/foundation.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/domain/models/photo.dart';

/// ViewModel managing paginated photos and infinite scroll for a single album.
class AlbumDetailViewModel extends ChangeNotifier {
  AlbumDetailViewModel({
    required this.albumId,
    required AuthRepository authRepository,
    required PhotoRepository photoRepository,
  })  : _authRepository = authRepository,
        _photoRepository = photoRepository {
    _photoRepository.addListener(_onRepositoryChanged);
  }

  final int albumId;
  final AuthRepository _authRepository;
  final PhotoRepository _photoRepository;

  List<Photo> _photos = const <Photo>[];
  List<Photo> get photos => _photos;

  int _totalCount = 0;
  int get totalCount => _totalCount;

  bool _hasMore = false;
  bool get hasMore => _hasMore;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  AppException? _error;
  AppException? get error => _error;

  AppException? _loadMoreError;
  AppException? get loadMoreError => _loadMoreError;

  Future<void> loadInitial() => _load(forceRefresh: false);

  Future<void> refresh() => _load(forceRefresh: true);

  /// Refreshes loaded album pages silently if signed image URLs expired.
  Future<void> refreshIfExpired() async {
    if (_isLoading || _isLoadingMore) {
      return;
    }
    if (!_photoRepository.isAlbumExpired(albumId)) {
      return;
    }
    try {
      await _photoRepository.refreshLoadedAlbumPages(
        albumId: albumId,
        userId: _authRepository.currentUser?.id,
      );
    } catch (_) {
      // Silent background refresh must not discard visible photos.
    }
  }

  void _onRepositoryChanged() {
    final updated = _photoRepository.peekAlbumPhotos(albumId);
    if (updated == null) {
      return;
    }
    _photos = updated.items;
    _totalCount = updated.totalCount;
    _hasMore = updated.hasMore;
    notifyListeners();
  }

  @override
  void dispose() {
    _photoRepository.removeListener(_onRepositoryChanged);
    super.dispose();
  }

  Future<void> _load({required bool forceRefresh}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    _loadMoreError = null;
    notifyListeners();

    try {
      final page = await _photoRepository.getAlbumPhotos(
        albumId: albumId,
        userId: _authRepository.currentUser?.id,
        forceRefresh: forceRefresh,
      );
      _photos = page.items;
      _totalCount = page.totalCount;
      _hasMore = page.hasMore;
    } on AppException catch (error) {
      _error = error;
    } catch (error) {
      _error = UnknownAppException(message: error.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final page = await _photoRepository.loadMoreAlbumPhotos(
        albumId: albumId,
      );
      _photos = page.items;
      _totalCount = page.totalCount;
      _hasMore = page.hasMore;
    } on AppException catch (error) {
      _loadMoreError = error;
    } catch (error) {
      _loadMoreError = UnknownAppException(message: error.toString());
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
