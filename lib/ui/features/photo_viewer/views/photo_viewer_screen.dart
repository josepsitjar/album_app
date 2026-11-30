import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:keepyourphoto_app/data/services/authenticated_cache_manager.dart';
import 'package:keepyourphoto_app/domain/models/photo.dart';
import 'package:keepyourphoto_app/ui/features/albums/view_models/album_detail_view_model.dart';

/// Navigation payload for [PhotoViewerScreen].
class PhotoViewerArgs {
  const PhotoViewerArgs({
    required this.initialPhotos,
    required this.initialIndex,
    this.albumTitle,
    this.albumDetailViewModel,
  });

  final List<Photo> initialPhotos;
  final int initialIndex;
  final String? albumTitle;
  final AlbumDetailViewModel? albumDetailViewModel;
}

/// Full-screen photo viewer keeping the app header with a back arrow,
/// horizontal swipe between photos, and touch zoom.
class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({
    super.key,
    required this.args,
    this.cacheManager,
  });

  final PhotoViewerArgs args;
  final BaseCacheManager? cacheManager;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  static const int _preloadThreshold = 3;

  late final PageController _pageController;
  late int _currentIndex;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.args.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _refreshIfPhotoUrlExpired(_currentIndex);
      }
    });
  }

  void _refreshIfPhotoUrlExpired(int index) {
    final viewModel = widget.args.albumDetailViewModel;
    final photos = _photos;
    if (viewModel == null || index < 0 || index >= photos.length) {
      return;
    }
    final url = photos[index].fullImageUrl;
    if (url != null && url.isNotEmpty && isSignedUrlExpiredOrExpiring(url)) {
      unawaited(viewModel.refreshIfExpired());
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<Photo> get _photos =>
      widget.args.albumDetailViewModel?.photos ?? widget.args.initialPhotos;

  String _resolveHeaderTitle(List<Photo> photos) {
    if (photos.isEmpty || _currentIndex >= photos.length) {
      return widget.args.albumTitle ?? '';
    }
    final photoTitle = photos[_currentIndex].title?.trim();
    if (photoTitle != null && photoTitle.isNotEmpty) {
      return photoTitle;
    }
    final albumTitle = widget.args.albumTitle?.trim();
    final counter = '${_currentIndex + 1} / ${photos.length}';
    if (albumTitle != null && albumTitle.isNotEmpty) {
      return '$albumTitle · $counter';
    }
    return counter;
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _isZoomed = false;
    });

    _refreshIfPhotoUrlExpired(index);

    final viewModel = widget.args.albumDetailViewModel;
    if (viewModel != null &&
        viewModel.hasMore &&
        index >= _photos.length - _preloadThreshold) {
      viewModel.loadMore();
    }
  }

  void _goToPage(int targetIndex) {
    if (targetIndex < 0 || targetIndex >= _photos.length) {
      return;
    }
    _pageController.animateToPage(
      targetIndex,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final listenable = widget.args.albumDetailViewModel ?? ValueNotifier<int>(0);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _goToPage(_currentIndex - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _goToPage(_currentIndex + 1),
      },
      child: Focus(
        autofocus: true,
        child: ListenableBuilder(
          listenable: listenable,
          builder: (context, _) {
            final photos = _photos;
            return Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                leading: BackButton(
                  key: const Key('photo_viewer_back_button'),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                title: Text(_resolveHeaderTitle(photos)),
              ),
              body: PageView.builder(
                key: const Key('photo_viewer_page_view'),
                controller: _pageController,
                physics: _isZoomed
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                onPageChanged: _onPageChanged,
                itemCount: photos.length,
                itemBuilder: (context, index) {
                  final photo = photos[index];
                  return _ZoomablePhotoPage(
                    photo: photo,
                    cacheManager: widget.cacheManager,
                    onZoomChanged: (zoomed) {
                      if (_isZoomed != zoomed) {
                        setState(() {
                          _isZoomed = zoomed;
                        });
                      }
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ZoomablePhotoPage extends StatefulWidget {
  const _ZoomablePhotoPage({
    required this.photo,
    required this.onZoomChanged,
    this.cacheManager,
  });

  final Photo photo;
  final ValueChanged<bool> onZoomChanged;
  final BaseCacheManager? cacheManager;

  @override
  State<_ZoomablePhotoPage> createState() => _ZoomablePhotoPageState();
}

class _ZoomablePhotoPageState extends State<_ZoomablePhotoPage> {
  final TransformationController _transformationController =
      TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    if (currentScale > 1.05) {
      _transformationController.value = Matrix4.identity();
      widget.onZoomChanged(false);
      return;
    }

    final tapPosition = _doubleTapDetails?.localPosition ?? Offset.zero;
    const zoomScale = 2.5;
    _transformationController.value = Matrix4.identity()
      ..translateByDouble(
        -tapPosition.dx * (zoomScale - 1),
        -tapPosition.dy * (zoomScale - 1),
        0,
        1,
      )
      ..scaleByDouble(zoomScale, zoomScale, 1, 1);
    widget.onZoomChanged(true);
  }

  @override
  Widget build(BuildContext context) {
    final fullUrl = widget.photo.fullImageUrl;
    final hasImage = fullUrl != null && fullUrl.isNotEmpty;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 1.0,
        maxScale: 4.0,
        onInteractionEnd: (_) {
          final scale = _transformationController.value.getMaxScaleOnAxis();
          widget.onZoomChanged(scale > 1.05);
        },
        child: SizedBox.expand(
          child: Hero(
            tag: 'album_photo_${widget.photo.id}',
            child: hasImage
                ? CachedNetworkImage(
                    imageUrl: fullUrl,
                    cacheKey: stableImageCacheKey(fullUrl),
                    cacheManager: widget.cacheManager,
                    fit: BoxFit.contain,
                    // Cap decoded width for Android RAM safety while preserving aspect ratio.
                    memCacheWidth: 2048,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(color: Colors.white70),
                    ),
                    errorWidget: (context, url, error) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 56,
                        color: Colors.white54,
                      ),
                    ),
                  )
                : const Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 56,
                      color: Colors.white54,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
