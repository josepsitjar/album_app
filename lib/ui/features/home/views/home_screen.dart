import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:go_router/go_router.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/features/home/view_models/home_view_model.dart';
import 'package:keepyourphoto_app/ui/features/home/views/widgets/album_grid_tile.dart';
import 'package:keepyourphoto_app/ui/features/home/views/widgets/create_album_dialog.dart';

/// Authenticated landing screen displaying a live album search bar,
/// the `+` tile, and the album grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    this.cacheManager,
  });

  final HomeViewModel viewModel;
  final BaseCacheManager? cacheManager;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _maxSearchBarWidth = 600.0;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.viewModel.searchQuery;
    widget.viewModel.addListener(_syncSearchController);
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_syncSearchController);
      widget.viewModel.addListener(_syncSearchController);
      _syncSearchController();
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncSearchController);
    _searchController.dispose();
    super.dispose();
  }

  void _syncSearchController() {
    if (widget.viewModel.searchQuery.isEmpty &&
        _searchController.text.isNotEmpty) {
      _searchController.clear();
    }
  }

  void _clearSearch() {
    _searchController.clear();
    widget.viewModel.clearSearch();
  }

  Future<void> _openCreateAlbumDialog(BuildContext context) async {
    await showDialog<bool>(
      context: context,
      builder: (context) => CreateAlbumDialog(
        onSubmit: widget.viewModel.createAlbum,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.appTitle),
            actions: [
              IconButton(
                key: const Key('home_logout_button'),
                onPressed: widget.viewModel.logout,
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
    final viewModel = widget.viewModel;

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

      return _buildScrollableMessage(
        context,
        icon: Icons.cloud_off_outlined,
        iconColor: Theme.of(context).colorScheme.error,
        message: errorMessage,
        action: FilledButton.icon(
          onPressed: () => viewModel.loadAlbums(refresh: true),
          icon: const Icon(Icons.refresh),
          label: Text(l10n.retryButton),
        ),
      );
    }

    final filteredAlbums = viewModel.filteredAlbums;
    final showCreateTile = !viewModel.isSearching;

    return Column(
      children: [
        if (viewModel.albums.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxSearchBarWidth),
                child: TextField(
                  key: const Key('album_search_field'),
                  controller: _searchController,
                  onChanged: viewModel.setSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.searchAlbumsHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    suffixIcon: viewModel.searchQuery.isNotEmpty
                        ? IconButton(
                            key: const Key('clear_album_search_button'),
                            tooltip: l10n.clearSearchTooltip,
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: viewModel.isSearching && filteredAlbums.isEmpty
              ? _buildScrollableMessage(
                  context,
                  icon: Icons.search_off,
                  iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                  message: l10n.noMatchingAlbums(viewModel.searchQuery.trim()),
                  action: OutlinedButton.icon(
                    key: const Key('empty_search_clear_button'),
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.clear),
                    label: Text(l10n.clearSearchButton),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => viewModel.loadAlbums(refresh: true),
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: filteredAlbums.length + (showCreateTile ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (showCreateTile && index == 0) {
                        return CreateAlbumTile(
                          onTap: () => _openCreateAlbumDialog(context),
                        );
                      }

                      final album =
                          filteredAlbums[showCreateTile ? index - 1 : index];
                      return AlbumGridTile(
                        album: album,
                        cacheManager: widget.cacheManager,
                        onTap: () => context.push(
                          '/albums/${album.id}',
                          extra: album,
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildScrollableMessage(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String message,
    required Widget action,
  }) {
    return RefreshIndicator(
      onRefresh: () => widget.viewModel.loadAlbums(refresh: true),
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
                      const SizedBox(height: 16),
                      action,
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
