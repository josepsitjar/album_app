import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:go_router/go_router.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/core/routing/app_router.dart';
import 'package:keepyourphoto_app/ui/features/albums/view_models/album_detail_view_model.dart';
import 'package:keepyourphoto_app/ui/features/albums/views/widgets/photo_grid_tile.dart';
import 'package:keepyourphoto_app/ui/features/photo_viewer/views/photo_viewer_screen.dart';

/// Album screen displaying paginated photos in an infinite-scroll grid.
class AlbumDetailScreen extends StatelessWidget {
  const AlbumDetailScreen({
    super.key,
    required this.albumId,
    required this.viewModel,
    this.albumTitle,
    this.cacheManager,
  });

  static const double _loadMoreTriggerThreshold = 300.0;

  final int albumId;
  final AlbumDetailViewModel viewModel;
  final String? albumTitle;
  final BaseCacheManager? cacheManager;

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.pixels >=
        notification.metrics.maxScrollExtent - _loadMoreTriggerThreshold) {
      viewModel.loadMore();
    }
    return false;
  }

  String get _headerTitle {
    final trimmedTitle = albumTitle?.trim();
    return trimmedTitle != null && trimmedTitle.isNotEmpty
        ? trimmedTitle
        : '#$albumId';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_headerTitle),
          ),
          body: _buildBody(context, l10n),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (viewModel.isLoading && viewModel.photos.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.error != null && viewModel.photos.isEmpty) {
      final errorMessage = switch (viewModel.error!) {
        NetworkException() => l10n.networkError,
        ServerException() => l10n.serverError,
        _ => l10n.loadPhotosError,
      };

      return _buildScrollableStatus(
        context,
        icon: Icons.cloud_off_outlined,
        iconColor: Theme.of(context).colorScheme.error,
        message: errorMessage,
        actionLabel: l10n.retryButton,
        onAction: viewModel.refresh,
      );
    }

    if (viewModel.photos.isEmpty) {
      return _buildScrollableStatus(
        context,
        icon: Icons.photo_library_outlined,
        iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
        message: l10n.emptyAlbumPhotos,
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(6),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 160,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                  childAspectRatio: 1.0,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final photo = viewModel.photos[index];
                    return PhotoGridTile(
                      photo: photo,
                      cacheManager: cacheManager,
                      onTap: () => context.push(
                        AppRoutes.photoViewer,
                        extra: PhotoViewerArgs(
                          initialPhotos: viewModel.photos,
                          initialIndex: index,
                          albumTitle: _headerTitle,
                          albumDetailViewModel: viewModel,
                        ),
                      ),
                    );
                  },
                  childCount: viewModel.photos.length,
                ),
              ),
            ),
            if (viewModel.isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              )
            else if (viewModel.loadMoreError != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 24,
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.loadMorePhotosError,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: viewModel.loadMore,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.retryButton),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableStatus(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 48, color: iconColor),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (actionLabel != null && onAction != null) ...[
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: onAction,
                          icon: const Icon(Icons.refresh),
                          label: Text(actionLabel),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
