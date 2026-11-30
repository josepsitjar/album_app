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

  static const Map<String, String> _diacriticMap = <String, String>{
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };

  final AuthRepository _authRepository;
  final AlbumRepository _albumRepository;
  final PhotoRepository? _photoRepository;

  List<Album> _albums = const <Album>[];
  List<Album> get albums => _albums;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  bool get isSearching => _searchQuery.trim().isNotEmpty;

  /// Albums matching all whitespace-separated words in [searchQuery] across
  /// title and description, ignoring case and common diacritics.
  List<Album> get filteredAlbums {
    final trimmed = _searchQuery.trim();
    if (trimmed.isEmpty) {
      return _albums;
    }

    final tokens = _normalizeForSearch(trimmed)
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
    if (tokens.isEmpty) {
      return _albums;
    }

    return List<Album>.unmodifiable(
      _albums.where((album) {
        final searchableText = _normalizeForSearch(
          '${album.title} ${album.description ?? ''}',
        );
        return tokens.every(searchableText.contains);
      }),
    );
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isCreating = false;
  bool get isCreating => _isCreating;

  AppException? _error;
  AppException? get error => _error;

  String get userDisplayName => _authRepository.currentUser?.displayName ?? '';

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() => setSearchQuery('');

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
    _searchQuery = '';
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
      _searchQuery = '';
    }
    notifyListeners();
  }

  static String _normalizeForSearch(String value) {
    final buffer = StringBuffer();
    for (final rune in value.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      if (char == '·') {
        continue;
      }
      buffer.write(_diacriticMap[char] ?? char);
    }
    return buffer.toString();
  }

  @override
  void dispose() {
    _albumRepository.removeListener(_onAlbumsUpdated);
    _authRepository.removeListener(_onAuthChanged);
    super.dispose();
  }
}
