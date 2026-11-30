import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';

/// Minimum window width where navigation switches from bottom bar to side rail.
const double largeScreenMinWidth = 600.0;

/// Adaptive navigation shell rendering a bottom [NavigationBar] on narrow
/// windows and a [NavigationRail] on wide windows.
class AdaptiveShellScaffold extends StatelessWidget {
  const AdaptiveShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > largeScreenMinWidth) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  key: const Key('adaptive_navigation_rail'),
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onDestinationSelected,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.photo_album_outlined),
                      selectedIcon: const Icon(Icons.photo_album),
                      label: Text(l10n.albumsNavLabel),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.cloud_upload_outlined),
                      selectedIcon: const Icon(Icons.cloud_upload),
                      label: Text(l10n.uploadNavLabel),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            key: const Key('adaptive_navigation_bar'),
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.photo_album_outlined),
                selectedIcon: const Icon(Icons.photo_album),
                label: l10n.albumsNavLabel,
              ),
              NavigationDestination(
                icon: const Icon(Icons.cloud_upload_outlined),
                selectedIcon: const Icon(Icons.cloud_upload),
                label: l10n.uploadNavLabel,
              ),
            ],
          ),
        );
      },
    );
  }
}
