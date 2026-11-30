import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/album_api_model.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/services/album_api_service.dart';
import 'package:keepyourphoto_app/domain/models/user.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/features/home/view_models/home_view_model.dart';
import 'package:keepyourphoto_app/ui/features/home/views/home_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAlbumApiService extends Mock implements AlbumApiService {}

void main() {
  late _MockAuthRepository authRepository;
  late _MockAlbumApiService albumApiService;
  late AlbumRepository albumRepository;
  late HomeViewModel viewModel;

  setUp(() {
    authRepository = _MockAuthRepository();
    albumApiService = _MockAlbumApiService();

    when(() => authRepository.addListener(any())).thenReturn(null);
    when(() => authRepository.removeListener(any())).thenReturn(null);
    when(() => authRepository.isAuthenticated).thenReturn(true);
    when(() => authRepository.currentUser).thenReturn(
      const User(id: 4, email: 'josep@keepyourphoto.com'),
    );
    when(() => albumApiService.fetchAlbums(userId: 4)).thenAnswer(
      (_) async => const <AlbumApiModel>[
        AlbumApiModel(
          pk: 1,
          title: 'Vacances 2023',
          description: 'Ruta pels Pirineus',
          user: 4,
          photos: <int>[1, 2],
        ),
        AlbumApiModel(
          pk: 2,
          title: 'Tió de Nadal',
          description: 'Festa a casa',
          user: 4,
          photos: <int>[3],
        ),
        AlbumApiModel(
          pk: 3,
          title: 'Platja',
          description: 'Estiu en família',
          user: 4,
          photos: <int>[4],
        ),
      ],
    );

    albumRepository = AlbumRepository(
      apiService: albumApiService,
      baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
    );
    viewModel = HomeViewModel(
      authRepository: authRepository,
      albumRepository: albumRepository,
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  Widget buildSubject() {
    return MaterialApp(
      locale: const Locale('ca'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeScreen(viewModel: viewModel),
    );
  }

  testWidgets('filters albums live while typing and hides create tile',
      (tester) async {
    await viewModel.loadAlbums();
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create_album_tile')), findsOneWidget);
    expect(find.text('Vacances 2023'), findsOneWidget);
    expect(find.text('Tió de Nadal'), findsOneWidget);
    expect(find.text('Platja'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('album_search_field')),
      'pirineus vacances',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create_album_tile')), findsNothing);
    expect(find.text('Vacances 2023'), findsOneWidget);
    expect(find.text('Tió de Nadal'), findsNothing);
    expect(find.text('Platja'), findsNothing);

    await tester.tap(find.byKey(const Key('clear_album_search_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create_album_tile')), findsOneWidget);
    expect(find.text('Vacances 2023'), findsOneWidget);
    expect(find.text('Tió de Nadal'), findsOneWidget);
    expect(find.text('Platja'), findsOneWidget);
  });

  testWidgets('shows empty search message and restores albums on clear button',
      (tester) async {
    await viewModel.loadAlbums();
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('album_search_field')),
      'inexistent',
    );
    await tester.pumpAndSettle();

    expect(find.text('Cap àlbum coincideix amb «inexistent».'), findsOneWidget);
    expect(find.byKey(const Key('album_tile_1')), findsNothing);

    await tester.tap(find.byKey(const Key('empty_search_clear_button')));
    await tester.pumpAndSettle();

    expect(find.text('Vacances 2023'), findsOneWidget);
    expect(find.text('Tió de Nadal'), findsOneWidget);
    expect(find.text('Platja'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const Key('album_search_field')),
    );
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('constrains album search field width on wide screens',
      (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await viewModel.loadAlbums();
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    final searchSize = tester.getSize(
      find.byKey(const Key('album_search_field')),
    );
    expect(searchSize.width, lessThanOrEqualTo(600.0));
  });
}
