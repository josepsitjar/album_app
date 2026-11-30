import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/album_api_service.dart';
import 'package:keepyourphoto_app/data/services/auth_api_service.dart';
import 'package:keepyourphoto_app/data/services/auth_interceptor.dart';
import 'package:keepyourphoto_app/data/services/authenticated_cache_manager.dart';
import 'package:keepyourphoto_app/data/services/photo_api_service.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/data/services/signed_url_refresh_coordinator.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/core/config/app_config.dart';
import 'package:keepyourphoto_app/ui/core/routing/app_router.dart';
import 'package:keepyourphoto_app/ui/core/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep decoded bitmaps bounded on mobile devices so browsing large albums
  // does not accumulate excessive RAM usage.
  PaintingBinding.instance.imageCache
    ..maximumSize = 150
    ..maximumSizeBytes = 50 << 20;

  final storageService = SecureStorageService();
  final baseOptions = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 15),
    headers: const <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  );

  late final AuthRepository authRepository;
  late final AuthenticatedCacheManager cacheManager;

  final apiDio = Dio(baseOptions)
    ..interceptors.add(
      AuthInterceptor(
        storageService: storageService,
        onSessionExpired: () => authRepository.handleSessionExpired(),
      ),
    );

  final authApiService = AuthApiService(dio: apiDio);
  final albumApiService = AlbumApiService(dio: apiDio);
  final albumRepository = AlbumRepository(apiService: albumApiService);
  final photoApiService = PhotoApiService(dio: apiDio);
  final photoRepository = PhotoRepository(apiService: photoApiService);

  authRepository = AuthRepository(
    apiService: authApiService,
    storageService: storageService,
    onSessionCleared: () async {
      albumRepository.clear();
      photoRepository.clear();
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      await cacheManager.emptyCache();
    },
  )..restoreSession();

  final refreshCoordinator = SignedUrlRefreshCoordinator(
    authRepository: authRepository,
    albumRepository: albumRepository,
    photoRepository: photoRepository,
  );

  cacheManager = AuthenticatedCacheManager(
    storageService: storageService,
    refreshSignedUrl: refreshCoordinator.resolveFreshUrl,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<SecureStorageService>.value(value: storageService),
        Provider<AuthApiService>.value(value: authApiService),
        Provider<AlbumApiService>.value(value: albumApiService),
        ChangeNotifierProvider<AlbumRepository>.value(value: albumRepository),
        Provider<PhotoApiService>.value(value: photoApiService),
        ChangeNotifierProvider<PhotoRepository>.value(value: photoRepository),
        Provider<AuthenticatedCacheManager?>.value(value: cacheManager),
        ChangeNotifierProvider<AuthRepository>.value(value: authRepository),
      ],
      child: KeepYourPhotoApp(
        authRepository: authRepository,
        albumRepository: albumRepository,
        photoRepository: photoRepository,
      ),
    ),
  );
}

/// Root application widget configured with Material 3, l10n, [GoRouter],
/// and foreground resume refresh for expiring signed media URLs.
class KeepYourPhotoApp extends StatefulWidget {
  const KeepYourPhotoApp({
    super.key,
    required this.authRepository,
    this.albumRepository,
    this.photoRepository,
  });

  final AuthRepository authRepository;
  final AlbumRepository? albumRepository;
  final PhotoRepository? photoRepository;

  @override
  State<KeepYourPhotoApp> createState() => _KeepYourPhotoAppState();
}

class _KeepYourPhotoAppState extends State<KeepYourPhotoApp> {
  late final GoRouter _router = createAppRouter(widget.authRepository);
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: _onAppResumed,
    );
  }

  void _onAppResumed() {
    if (!widget.authRepository.isAuthenticated) {
      return;
    }
    final userId = widget.authRepository.currentUser?.id;
    final albumRepo = widget.albumRepository;
    if (albumRepo != null) {
      unawaited(albumRepo.refreshIfExpired(userId: userId).catchError((_) {}));
    }
    final photoRepo = widget.photoRepository;
    if (photoRepo != null) {
      unawaited(
        photoRepo.refreshLoadedAlbumsIfExpired(userId: userId).catchError((_) {}),
      );
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
