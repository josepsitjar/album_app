import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:go_router/go_router.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/features/home/view_models/home_view_model.dart';
import 'package:keepyourphoto_app/ui/features/home/views/widgets/album_grid_tile.dart';
import 'package:keepyourphoto_app/ui/features/home/views/widgets/create_album_dialog.dart';

/// Authenticated landing screen displaying the `+` tile and album grid.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    this.cacheManager,
  });

  final HomeViewModel viewModel;
  final BaseCacheManager? cacheManager;

  Future<void> _openCreateAlbumDialog(BuildContext context) async {
    await showDialog<bool>(
      context: context,
      builder: (context) => CreateAlbumDialog(
        onSubmit: viewModel.createAlbum,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.appTitle),
            actions: [
              IconButton(
                key: const Key('home_logout_button'),
                onPressed: viewModel.logout,
                tooltip: l10n.logoutTooltip,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: _buildBody(context, l10n),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (viewModel.isLoading && viewModel.albums.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.error != null && viewModel.albums.isEmpty) {
      final errorMessage = switch (viewModel.error!) {
        NetworkException() => l10n.networkError,
        ServerException() => l10n.serverError,
        _ => l10n.loadAlbumsError,
      };

      return RefreshIndicator(
        onRefresh: () => viewModel.loadAlbums(refresh: true),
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
                        Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => viewModel.loadAlbums(refresh: true),
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.retryButton),
                        ),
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

    return RefreshIndicator(
      onRefresh: () => viewModel.loadAlbums(refresh: true),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.0,
        ),
        itemCount: 1 + viewModel.albums.length,
        itemBuilder: (context, index) {
          if (index == 0) {
            return CreateAlbumTile(
              onTap: () => _openCreateAlbumDialog(context),
            );
          }

          final album = viewModel.albums[index - 1];
          return AlbumGridTile(
            album: album,
            cacheManager: cacheManager,
            onTap: () => context.push(
              '/albums/${album.id}',
              extra: album,
            ),
          );
        },
      ),
    );
  }
}
