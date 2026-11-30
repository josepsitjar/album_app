import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/album_api_model.dart';
import 'package:keepyourphoto_app/data/models/paginated_photos_api_model.dart';
import 'package:keepyourphoto_app/data/models/photo_api_model.dart';
import 'package:keepyourphoto_app/data/models/user_info_api_model.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/album_api_service.dart';
import 'package:keepyourphoto_app/data/services/auth_api_service.dart';
import 'package:keepyourphoto_app/data/services/authenticated_cache_manager.dart';
import 'package:keepyourphoto_app/data/services/photo_api_service.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/domain/models/auth_token.dart';
import 'package:keepyourphoto_app/main.dart';
import 'package:keepyourphoto_app/ui/features/albums/views/album_detail_screen.dart';
import 'package:keepyourphoto_app/ui/features/auth/views/login_screen.dart';
import 'package:keepyourphoto_app/ui/features/home/views/home_screen.dart';
import 'package:keepyourphoto_app/ui/features/photo_viewer/views/photo_viewer_screen.dart';
import 'package:keepyourphoto_app/ui/features/upload/views/upload_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockAuthApiService extends Mock implements AuthApiService {}

class _MockAlbumApiService extends Mock implements AlbumApiService {}

class _MockPhotoApiService extends Mock implements PhotoApiService {}

class _MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late _MockAuthApiService authApiService;
  late _MockAlbumApiService albumApiService;
  late _MockPhotoApiService photoApiService;
  late _MockSecureStorageService storageService;
  late AuthRepository authRepository;
  late AlbumRepository albumRepository;
  late PhotoRepository photoRepository;

  const sampleToken = AuthToken(
    token: 'drf-token-123',
    userId: 4,
    email: 'josep@keepyourphoto.com',
  );

  setUpAll(() {
    registerFallbackValue(sampleToken);
  });

  setUp(() {
    authApiService = _MockAuthApiService();
    albumApiService = _MockAlbumApiService();
    photoApiService = _MockPhotoApiService();
    storageService = _MockSecureStorageService();
    authRepository = AuthRepository(
      apiService: authApiService,
      storageService: storageService,
    );
    albumRepository = AlbumRepository(
      apiService: albumApiService,
      baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
    );
    photoRepository = PhotoRepository(
      apiService: photoApiService,
      baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
    );
  });

  Widget buildTestApp() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AlbumRepository>.value(value: albumRepository),
        ChangeNotifierProvider<PhotoRepository>.value(value: photoRepository),
        Provider<AuthenticatedCacheManager?>.value(value: null),
        ChangeNotifierProvider<AuthRepository>.value(value: authRepository),
      ],
      child: KeepYourPhotoApp(authRepository: authRepository),
    );
  }

  testWidgets(
      'logs in, opens album infinite scroll photo grid, opens fullscreen viewer, creates album, and logs out',
      (tester) async {
    const nextUrl =
        'https://www.keepyourphoto.com/apidjrframework/photos/?page=2&album=37';
    final page1Photos = List<PhotoApiModel>.generate(
      18,
      (index) => PhotoApiModel(pk: index + 1, title: 'Photo ${index + 1}'),
    );
    final page2Photos = List<PhotoApiModel>.generate(
      4,
      (index) => PhotoApiModel(pk: 100 + index, title: 'Photo ${100 + index}'),
    );

    when(() => storageService.readToken()).thenAnswer((_) async => null);
    when(() => storageService.saveToken(sampleToken)).thenAnswer((_) async {});
    when(() => storageService.saveUsername('josep@keepyourphoto.com'))
        .thenAnswer((_) async {});
    when(() => storageService.clearToken()).thenAnswer((_) async {});
    when(
      () => authApiService.login(
        username: 'josep@keepyourphoto.com',
        password: 'secret',
      ),
    ).thenAnswer((_) async => sampleToken);
    when(() => authApiService.fetchUserInfo()).thenAnswer(
      (_) async => const UserInfoApiModel(paid: true),
    );
    when(() => albumApiService.fetchAlbums(userId: 4)).thenAnswer(
      (_) async => <AlbumApiModel>[
        const AlbumApiModel(
          pk: 37,
          title: 'Muntanya',
          user: 4,
          photos: <int>[1, 2],
        ),
      ],
    );
    when(
      () => photoApiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
    ).thenAnswer(
      (_) async => PaginatedPhotosApiModel(
        count: 22,
        next: nextUrl,
        results: page1Photos,
      ),
    );
    when(() => photoApiService.fetchNextPage(nextUrl)).thenAnswer(
      (_) async => PaginatedPhotosApiModel(
        count: 22,
        next: null,
        results: page2Photos,
      ),
    );
    when(
      () => albumApiService.createAlbum(
        title: 'Platja',
        description: 'Estiu',
        userId: 4,
        imagePath: null,
      ),
    ).thenAnswer(
      (_) async => const AlbumApiModel(
        pk: 38,
        title: 'Platja',
        description: 'Estiu',
        user: 4,
      ),
    );

    tester.view.physicalSize = const Size(420, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await authRepository.restoreSession();
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login_username_field')),
      'josep@keepyourphoto.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'secret',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(const Key('adaptive_navigation_bar')), findsOneWidget);
    expect(find.byKey(const Key('adaptive_navigation_rail')), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('KeepYourPhoto'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('josep@keepyourphoto.com'),
      ),
      findsNothing,
    );

    // Switch to Upload tab via bottom NavigationBar.
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(find.byType(UploadScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('KeepYourPhoto'),
      ),
      findsOneWidget,
    );
    expect(find.text('Upload your images'), findsOneWidget);

    // Switch back to Albums tab preserving state without refetching.
    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    verify(() => albumApiService.fetchAlbums(userId: 4)).called(1);

    // Leading '+' tile appears before the album tiles.
    final createTileFinder = find.byKey(const Key('create_album_tile'));
    final albumTileFinder = find.byKey(const Key('album_tile_37'));
    expect(createTileFinder, findsOneWidget);
    expect(albumTileFinder, findsOneWidget);
    expect(
      tester.getTopLeft(createTileFinder).dx,
      lessThan(tester.getTopLeft(albumTileFinder).dx),
    );

    // Tapping an album opens AlbumDetailScreen (hiding bottom bar) and loads page 1.
    await tester.tap(albumTileFinder);
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailScreen), findsOneWidget);
    expect(find.byKey(const Key('adaptive_navigation_bar')), findsNothing);
    expect(find.byKey(const Key('adaptive_navigation_rail')), findsNothing);
    expect(find.byKey(const Key('photo_tile_1')), findsOneWidget);

    // Scrolling triggers loading page 2 via DRF `next` URL.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    verify(() => photoApiService.fetchNextPage(nextUrl)).called(1);
    await tester.scrollUntilVisible(
      find.byKey(const Key('photo_tile_100')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('photo_tile_100')), findsOneWidget);

    // Tapping a photo opens PhotoViewerScreen keeping AppBar with back arrow.
    await tester.ensureVisible(find.byKey(const Key('photo_tile_100')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photo_tile_100')));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewerScreen), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byKey(const Key('photo_viewer_back_button')), findsOneWidget);
    expect(find.byKey(const Key('photo_viewer_page_view')), findsOneWidget);

    // Tapping the back button exits viewer back to AlbumDetailScreen.
    await tester.tap(find.byKey(const Key('photo_viewer_back_button')));
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailScreen), findsOneWidget);

    // Navigate back to HomeScreen.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('KeepYourPhoto'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('josep@keepyourphoto.com'),
      ),
      findsNothing,
    );

    // Tapping '+' opens the create album dialog and creates a new album.
    await tester.tap(createTileFinder);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('create_album_title_field')),
      'Platja',
    );
    await tester.enterText(
      find.byKey(const Key('create_album_description_field')),
      'Estiu',
    );
    await tester.tap(find.byKey(const Key('create_album_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('album_tile_38')), findsOneWidget);

    // Logging out returns to LoginScreen.
    await tester.tap(find.byKey(const Key('home_logout_button')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('displays error message when backend rejects credentials',
      (tester) async {
    when(() => storageService.readToken()).thenAnswer((_) async => null);
    when(
      () => authApiService.login(
        username: 'josep@keepyourphoto.com',
        password: 'wrong',
      ),
    ).thenThrow(
      const ValidationException(
        message: 'Unable to log in with provided credentials.',
      ),
    );

    await authRepository.restoreSession();
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_username_field')),
      'josep@keepyourphoto.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'wrong',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      find.text('Unable to log in with provided credentials.'),
      findsOneWidget,
    );
  });

  testWidgets('constrains login form width on wide screens', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(() => storageService.readToken()).thenAnswer((_) async => null);
    await authRepository.restoreSession();

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    final formSize = tester.getSize(find.byType(Form));
    expect(formSize.width, lessThanOrEqualTo(480.0));
  });

  testWidgets('switches between NavigationBar and NavigationRail at 600dp',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(() => storageService.readToken())
        .thenAnswer((_) async => sampleToken);
    when(() => storageService.readUsername())
        .thenAnswer((_) async => 'josep@keepyourphoto.com');
    when(() => storageService.readUserId()).thenAnswer((_) async => 4);
    when(() => authApiService.fetchUserInfo()).thenAnswer(
      (_) async => const UserInfoApiModel(paid: true),
    );
    when(() => albumApiService.fetchAlbums(userId: 4)).thenAnswer(
      (_) async => const <AlbumApiModel>[],
    );

    await authRepository.restoreSession();

    tester.view.physicalSize = const Size(420, 840);
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('adaptive_navigation_bar')), findsOneWidget);
    expect(find.byKey(const Key('adaptive_navigation_rail')), findsNothing);

    tester.view.physicalSize = const Size(900, 700);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('adaptive_navigation_rail')), findsOneWidget);
    expect(find.byKey(const Key('adaptive_navigation_bar')), findsNothing);
  });
}
