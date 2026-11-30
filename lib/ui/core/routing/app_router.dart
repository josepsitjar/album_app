import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/authenticated_cache_manager.dart';
import 'package:keepyourphoto_app/domain/models/album.dart';
import 'package:keepyourphoto_app/ui/core/widgets/adaptive_shell_scaffold.dart';
import 'package:keepyourphoto_app/ui/features/albums/view_models/album_detail_view_model.dart';
import 'package:keepyourphoto_app/ui/features/albums/views/album_detail_screen.dart';
import 'package:keepyourphoto_app/ui/features/auth/view_models/login_view_model.dart';
import 'package:keepyourphoto_app/ui/features/auth/views/login_screen.dart';
import 'package:keepyourphoto_app/ui/features/home/view_models/home_view_model.dart';
import 'package:keepyourphoto_app/ui/features/home/views/home_screen.dart';
import 'package:keepyourphoto_app/ui/features/photo_viewer/views/photo_viewer_screen.dart';
import 'package:keepyourphoto_app/ui/features/upload/view_models/upload_view_model.dart';
import 'package:keepyourphoto_app/ui/features/upload/views/upload_screen.dart';
import 'package:provider/provider.dart';

/// Route paths for the application.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/';
  static const String upload = '/upload';
  static const String albumDetail = '/albums/:id';
  static const String photoViewer = '/photo-viewer';
}

/// Builds the [GoRouter] configured with authentication redirects and the
/// adaptive bottom-bar / side-rail shell.
GoRouter createAppRouter(AuthRepository authRepository) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: authRepository,
    redirect: (context, state) {
      final location = state.matchedLocation;

      if (authRepository.isInitializing) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      if (!authRepository.isAuthenticated) {
        return location == AppRoutes.login ? null : AppRoutes.login;
      }

      if (location == AppRoutes.login || location == AppRoutes.splash) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => ChangeNotifierProvider<LoginViewModel>(
          create: (context) => LoginViewModel(
            authRepository: context.read<AuthRepository>(),
          ),
          child: Consumer<LoginViewModel>(
            builder: (context, viewModel, _) =>
                LoginScreen(viewModel: viewModel),
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AdaptiveShellScaffold(
          navigationShell: navigationShell,
        ),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) =>
                    ChangeNotifierProvider<HomeViewModel>(
                  create: (context) => HomeViewModel(
                    authRepository: context.read<AuthRepository>(),
                    albumRepository: context.read<AlbumRepository>(),
                    photoRepository: context.read<PhotoRepository>(),
                  )..loadAlbums(),
                  child: Consumer<HomeViewModel>(
                    builder: (context, viewModel, _) => HomeScreen(
                      viewModel: viewModel,
                      cacheManager: context.read<AuthenticatedCacheManager?>(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.upload,
                builder: (context, state) =>
                    ChangeNotifierProvider<UploadViewModel>(
                  create: (context) => UploadViewModel(
                    authRepository: context.read<AuthRepository>(),
                    albumRepository: context.read<AlbumRepository>(),
                    photoRepository: context.read<PhotoRepository>(),
                  )..loadAlbums(),
                  child: Consumer<UploadViewModel>(
                    builder: (context, viewModel, _) => UploadScreen(
                      viewModel: viewModel,
                      onLogout: () => context.read<AuthRepository>().logout(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.albumDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final extra = state.extra;
          final albumTitle = extra is Album ? extra.title : null;

          return ChangeNotifierProvider<AlbumDetailViewModel>(
            create: (context) => AlbumDetailViewModel(
              albumId: id,
              authRepository: context.read<AuthRepository>(),
              photoRepository: context.read<PhotoRepository>(),
            )..loadInitial(),
            child: Consumer<AlbumDetailViewModel>(
              builder: (context, viewModel, _) => AlbumDetailScreen(
                albumId: id,
                albumTitle: albumTitle,
                viewModel: viewModel,
                cacheManager: context.read<AuthenticatedCacheManager?>(),
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.photoViewer,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra;
          if (args is! PhotoViewerArgs) {
            return const SizedBox.shrink();
          }
          return PhotoViewerScreen(
            args: args,
            cacheManager: context.read<AuthenticatedCacheManager?>(),
          );
        },
      ),
    ],
  );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
