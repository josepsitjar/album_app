import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/temp_file_cleaner.dart';
import 'package:keepyourphoto_app/domain/models/album.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';

/// ViewModel managing the multi-image upload form state and progress.
class UploadViewModel extends ChangeNotifier {
  UploadViewModel({
    required AuthRepository authRepository,
    required AlbumRepository albumRepository,
    required PhotoRepository photoRepository,
  })  : _authRepository = authRepository,
        _albumRepository = albumRepository,
        _photoRepository = photoRepository {
    _albums = _albumRepository.cachedAlbums;
    _albumRepository.addListener(_onAlbumsChanged);
    _authRepository.addListener(_onAuthChanged);
  }

  final AuthRepository _authRepository;
  final AlbumRepository _albumRepository;
  final PhotoRepository _photoRepository;

  List<Album> _albums = const <Album>[];
  List<Album> get albums => _albums;

  bool _isLoadingAlbums = false;
  bool get isLoadingAlbums => _isLoadingAlbums;

  AppException? _albumsError;
  AppException? get albumsError => _albumsError;

  int? _selectedAlbumId;
  int? get selectedAlbumId => _selectedAlbumId;

  final List<XFile> _selectedImages = <XFile>[];
  List<XFile> get selectedImages => List<XFile>.unmodifiable(_selectedImages);

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  int _uploadedCount = 0;
  int get uploadedCount => _uploadedCount;

  int _totalToUpload = 0;
  int get totalToUpload => _totalToUpload;

  AppException? _uploadError;
  AppException? get uploadError => _uploadError;

  int? _lastUploadedCount;
  int? get lastUploadedCount => _lastUploadedCount;

  Future<void> loadAlbums({bool refresh = false}) async {
    if (!_authRepository.isAuthenticated || _isLoadingAlbums) {
      return;
    }

    _isLoadingAlbums = true;
    _albumsError = null;
    notifyListeners();

    try {
      _albums = await _albumRepository.getAlbums(
        userId: _authRepository.currentUser?.id,
        forceRefresh: refresh,
      );
      if (_selectedAlbumId != null &&
          !_albums.any((album) => album.id == _selectedAlbumId)) {
        _selectedAlbumId = null;
      }
    } on AppException catch (error) {
      _albumsError = error;
    } catch (error) {
      _albumsError = UnknownAppException(message: error.toString());
    } finally {
      _isLoadingAlbums = false;
      notifyListeners();
    }
  }

  void selectAlbum(int? albumId) {
    _selectedAlbumId = albumId;
    _uploadError = null;
    _lastUploadedCount = null;
    notifyListeners();
  }

  void addImages(List<XFile> files) {
    if (files.isEmpty) return;

    final existingPaths = <String>{for (final f in _selectedImages) f.path};
    var added = false;
    for (final file in files) {
      if (existingPaths.add(file.path)) {
        _selectedImages.add(file);
        added = true;
      }
    }
    if (!added) return;

    _uploadError = null;
    _lastUploadedCount = null;
    notifyListeners();
  }

  void removeImageAt(int index) {
    if (index < 0 || index >= _selectedImages.length || _isUploading) {
      return;
    }
    final removed = _selectedImages.removeAt(index);
    unawaited(deleteTempPickedFileIfCached(removed.path));
    notifyListeners();
  }

  Future<bool> uploadImages({required String description}) async {
    if (_isUploading) return false;

    final album =
        _albums.where((item) => item.id == _selectedAlbumId).firstOrNull;
    if (album == null || _selectedImages.isEmpty) {
      return false;
    }

    final pending = List<XFile>.from(_selectedImages);
    _isUploading = true;
    _uploadedCount = 0;
    _totalToUpload = pending.length;
    _uploadError = null;
    _lastUploadedCount = null;
    notifyListeners();

    final trimmedDescription = description.trim();

    try {
      for (final file in pending) {
        final fileName =
            file.name.isNotEmpty ? file.name : file.path.split('/').last;
        await _photoRepository.uploadPhoto(
          albumId: album.id,
          albumTitle: album.title,
          filePath: file.path,
          fileName: fileName,
          description: trimmedDescription,
        );
        _uploadedCount++;
        _selectedImages.removeWhere((item) => item.path == file.path);
        await deleteTempPickedFileIfCached(file.path);
        notifyListeners();
      }

      try {
        await _albumRepository.getAlbums(
          userId: _authRepository.currentUser?.id,
          forceRefresh: true,
        );
      } catch (_) {
        // Album cover/count refresh is best-effort after upload succeeds.
      }

      _lastUploadedCount = _totalToUpload;
      return true;
    } on AppException catch (error) {
      _uploadError = error;
      return false;
    } catch (error) {
      _uploadError = UnknownAppException(message: error.toString());
      return false;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  void _onAlbumsChanged() {
    _albums = _albumRepository.cachedAlbums;
    if (_selectedAlbumId != null &&
        !_albums.any((album) => album.id == _selectedAlbumId)) {
      _selectedAlbumId = null;
    }
    notifyListeners();
  }

  void _onAuthChanged() {
    if (!_authRepository.isAuthenticated) {
      for (final file in _selectedImages) {
        unawaited(deleteTempPickedFileIfCached(file.path));
      }
      _albums = const <Album>[];
      _selectedAlbumId = null;
      _selectedImages.clear();
      _uploadError = null;
      _albumsError = null;
      _lastUploadedCount = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _albumRepository.removeListener(_onAlbumsChanged);
    _authRepository.removeListener(_onAuthChanged);
    super.dispose();
  }
}
