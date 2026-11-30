import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepyourphoto_app/data/models/album_api_model.dart';
import 'package:keepyourphoto_app/data/models/photo_api_model.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/album_api_service.dart';
import 'package:keepyourphoto_app/data/services/auth_api_service.dart';
import 'package:keepyourphoto_app/data/services/photo_api_service.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/domain/models/user.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/core/theme/app_theme.dart';
import 'package:keepyourphoto_app/ui/features/upload/view_models/upload_view_model.dart';
import 'package:keepyourphoto_app/ui/features/upload/views/upload_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthApiService extends Mock implements AuthApiService {}

class _MockAlbumApiService extends Mock implements AlbumApiService {}

class _MockPhotoApiService extends Mock implements PhotoApiService {}

class _MockSecureStorageService extends Mock implements SecureStorageService {}

class _TestAuthRepository extends AuthRepository {
  _TestAuthRepository({
    required super.apiService,
    required super.storageService,
  });

  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitializing => false;

  @override
  User? get currentUser => const User(id: 4, email: 'josep@keepyourphoto.com');
}

void main() {
  late _MockAuthApiService authApiService;
  late _MockAlbumApiService albumApiService;
  late _MockPhotoApiService photoApiService;
  late _MockSecureStorageService storageService;
  late AuthRepository authRepository;
  late AlbumRepository albumRepository;
  late PhotoRepository photoRepository;
  late UploadViewModel viewModel;

  setUp(() {
    authApiService = _MockAuthApiService();
    albumApiService = _MockAlbumApiService();
    photoApiService = _MockPhotoApiService();
    storageService = _MockSecureStorageService();
    authRepository = _TestAuthRepository(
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
    when(() => albumApiService.fetchAlbums(userId: 4)).thenAnswer(
      (_) async => const <AlbumApiModel>[
        AlbumApiModel(pk: 37, title: 'Estiu', user: 4),
        AlbumApiModel(pk: 38, title: 'Hivern', user: 4),
      ],
    );
    viewModel = UploadViewModel(
      authRepository: authRepository,
      albumRepository: albumRepository,
      photoRepository: photoRepository,
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  Widget buildSubject({PickMultiImagesCallback? pickImages}) {
    return MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: UploadScreen(
        viewModel: viewModel,
        onLogout: () {},
        pickImages: pickImages,
      ),
    );
  }

  testWidgets(
      'validates required album & images, allows optional description, and uploads multiple images',
      (tester) async {
    when(
      () => photoApiService.uploadPhoto(
        filePath: any(named: 'filePath'),
        fileName: any(named: 'fileName'),
        albumTitle: 'Estiu',
        description: 'Vacances',
      ),
    ).thenAnswer(
      (_) async => const PhotoApiModel(pk: 1, title: 'img.jpg', album: 37),
    );

    await viewModel.loadAlbums();
    await tester.pumpWidget(
      buildSubject(
        pickImages: () async => <XFile>[
          XFile('/tmp/img1.jpg', name: 'img1.jpg'),
          XFile('/tmp/img2.jpg', name: 'img2.jpg'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Submitting without album or images shows both validation messages.
    await tester.tap(find.byKey(const Key('upload_submit_button')));
    await tester.pump();
    expect(find.text('Please select an album.'), findsOneWidget);
    expect(find.text('Please select at least one image.'), findsOneWidget);

    // Select album from dropdown.
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estiu').last);
    await tester.pumpAndSettle();

    // Enter optional description.
    await tester.enterText(
      find.byKey(const Key('upload_description_field')),
      'Vacances',
    );

    // Pick multiple images.
    await tester.tap(find.byKey(const Key('upload_pick_images_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('upload_preview_0')), findsOneWidget);
    expect(find.byKey(const Key('upload_preview_1')), findsOneWidget);

    // Upload both images.
    await tester.tap(find.byKey(const Key('upload_submit_button')));
    await tester.pumpAndSettle();

    verify(
      () => photoApiService.uploadPhoto(
        filePath: '/tmp/img1.jpg',
        fileName: 'img1.jpg',
        albumTitle: 'Estiu',
        description: 'Vacances',
      ),
    ).called(1);
    verify(
      () => photoApiService.uploadPhoto(
        filePath: '/tmp/img2.jpg',
        fileName: 'img2.jpg',
        albumTitle: 'Estiu',
        description: 'Vacances',
      ),
    ).called(1);

    expect(find.text('2 images uploaded successfully.'), findsOneWidget);
    expect(viewModel.selectedImages, isEmpty);
  });

  testWidgets('constrains upload form width on wide screens and shows quota error',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(
      () => photoApiService.uploadPhoto(
        filePath: any(named: 'filePath'),
        fileName: any(named: 'fileName'),
        albumTitle: 'Estiu',
        description: '',
      ),
    ).thenThrow(const StorageQuotaException());

    await viewModel.loadAlbums();
    await tester.pumpWidget(
      buildSubject(
        pickImages: () async => <XFile>[
          XFile('/tmp/img1.jpg', name: 'img1.jpg'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final formSize = tester.getSize(find.byType(Form));
    expect(formSize.width, lessThanOrEqualTo(600.0));

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estiu').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('upload_pick_images_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('upload_submit_button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Storage limit exceeded for your account.'),
      findsOneWidget,
    );
  });
}
