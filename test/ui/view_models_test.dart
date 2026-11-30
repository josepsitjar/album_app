import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/domain/models/album.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/domain/models/paginated_photos.dart';
import 'package:keepyourphoto_app/domain/models/photo.dart';
import 'package:keepyourphoto_app/domain/models/user.dart';
import 'package:keepyourphoto_app/ui/features/albums/view_models/album_detail_view_model.dart';
import 'package:keepyourphoto_app/ui/features/auth/view_models/login_view_model.dart';
import 'package:keepyourphoto_app/ui/features/home/view_models/home_view_model.dart';
import 'package:keepyourphoto_app/ui/features/upload/view_models/upload_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAlbumRepository extends Mock implements AlbumRepository {}

class _MockPhotoRepository extends Mock implements PhotoRepository {}

void main() {
  group('LoginViewModel', () {
    late _MockAuthRepository repository;
    late LoginViewModel viewModel;

    setUp(() {
      repository = _MockAuthRepository();
      viewModel = LoginViewModel(authRepository: repository);
    });

    test('toggles password visibility', () {
      expect(viewModel.obscurePassword, isTrue);
      viewModel.togglePasswordVisibility();
      expect(viewModel.obscurePassword, isFalse);
    });

    test('trims username and returns true on successful login', () async {
      when(
        () => repository.login(username: 'josep', password: 'secret'),
      ).thenAnswer(
        (_) async => const User(email: 'josep@keepyourphoto.com'),
      );

      final result = await viewModel.login(
        username: '  josep  ',
        password: 'secret',
      );

      expect(result, isTrue);
      expect(viewModel.isSubmitting, isFalse);
      expect(viewModel.error, isNull);
    });

    test('exposes AppException and returns false on failed login', () async {
      when(
        () => repository.login(username: 'josep', password: 'wrong'),
      ).thenThrow(const AuthException(statusCode: 401));

      final result = await viewModel.login(
        username: 'josep',
        password: 'wrong',
      );

      expect(result, isFalse);
      expect(viewModel.isSubmitting, isFalse);
      expect(viewModel.error, isA<AuthException>());

      viewModel.clearError();
      expect(viewModel.error, isNull);
    });
  });

  group('HomeViewModel', () {
    late _MockAuthRepository authRepository;
    late _MockAlbumRepository albumRepository;
    late HomeViewModel viewModel;

    setUp(() {
      authRepository = _MockAuthRepository();
      albumRepository = _MockAlbumRepository();
      when(() => authRepository.addListener(any())).thenReturn(null);
      when(() => authRepository.removeListener(any())).thenReturn(null);
      when(() => albumRepository.addListener(any())).thenReturn(null);
      when(() => albumRepository.removeListener(any())).thenReturn(null);
      when(() => authRepository.isAuthenticated).thenReturn(true);
      when(() => authRepository.currentUser).thenReturn(
        const User(id: 4, email: 'josep@keepyourphoto.com'),
      );
      when(() => albumRepository.clear()).thenReturn(null);
      when(() => authRepository.logout()).thenAnswer((_) async {});

      viewModel = HomeViewModel(
        authRepository: authRepository,
        albumRepository: albumRepository,
      );
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('loads albums and exposes userDisplayName', () async {
      const sampleAlbum = Album(id: 37, title: 'Vacances', userId: 4);
      when(() => albumRepository.getAlbums(userId: 4, forceRefresh: false))
          .thenAnswer((_) async => <Album>[sampleAlbum]);

      await viewModel.loadAlbums();

      expect(viewModel.userDisplayName, 'josep@keepyourphoto.com');
      expect(viewModel.albums, <Album>[sampleAlbum]);
      expect(viewModel.error, isNull);
    });

    test('creates album and refreshes album list', () async {
      const created = Album(id: 99, title: 'Nou album', userId: 4);
      when(
        () => albumRepository.createAlbum(
          title: 'Nou album',
          description: 'Descripcio',
          userId: 4,
          imagePath: null,
        ),
      ).thenAnswer((_) async => created);
      when(() => albumRepository.getAlbums(userId: 4))
          .thenAnswer((_) async => <Album>[created]);

      final error = await viewModel.createAlbum(
        title: '  Nou album  ',
        description: ' Descripcio ',
      );

      expect(error, isNull);
      expect(viewModel.albums, <Album>[created]);
    });

    test('clears album cache on logout', () async {
      await viewModel.logout();

      verify(() => albumRepository.clear()).called(1);
      verify(() => authRepository.logout()).called(1);
    });

    test('filters albums live by title and description ignoring case and accents',
        () async {
      const a1 = Album(
        id: 1,
        title: 'Vacances 2023',
        description: 'Ruta pels Pirineus',
        userId: 4,
      );
      const a2 = Album(
        id: 2,
        title: 'Tió de Nadal',
        description: 'Festa familiar',
        userId: 4,
      );
      const a3 = Album(
        id: 3,
        title: 'Guarderia Acuarel·la',
        description: 'Fotos de P4',
        userId: 4,
      );
      when(() => albumRepository.getAlbums(userId: 4, forceRefresh: false))
          .thenAnswer((_) async => <Album>[a1, a2, a3]);

      await viewModel.loadAlbums();
      expect(viewModel.filteredAlbums, <Album>[a1, a2, a3]);
      expect(viewModel.isSearching, isFalse);

      viewModel.setSearchQuery('tio');
      expect(viewModel.isSearching, isTrue);
      expect(viewModel.filteredAlbums, <Album>[a2]);

      viewModel.setSearchQuery('pirineus vacances');
      expect(viewModel.filteredAlbums, <Album>[a1]);

      viewModel.setSearchQuery('acuarella p4');
      expect(viewModel.filteredAlbums, <Album>[a3]);

      viewModel.clearSearch();
      expect(viewModel.isSearching, isFalse);
      expect(viewModel.filteredAlbums, <Album>[a1, a2, a3]);

      viewModel.setSearchQuery('nadal');
      await viewModel.logout();
      expect(viewModel.searchQuery, isEmpty);
      expect(viewModel.filteredAlbums, isEmpty);
    });
  });

  group('AlbumDetailViewModel', () {
    late _MockAuthRepository authRepository;
    late _MockPhotoRepository photoRepository;
    late AlbumDetailViewModel viewModel;

    setUp(() {
      authRepository = _MockAuthRepository();
      photoRepository = _MockPhotoRepository();
      when(() => photoRepository.addListener(any())).thenReturn(null);
      when(() => photoRepository.removeListener(any())).thenReturn(null);
      when(() => authRepository.currentUser).thenReturn(
        const User(id: 4, email: 'josep@keepyourphoto.com'),
      );
      viewModel = AlbumDetailViewModel(
        albumId: 37,
        authRepository: authRepository,
        photoRepository: photoRepository,
      );
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('loads initial page and deduplicates concurrent loadMore calls',
        () async {
      when(
        () => photoRepository.getAlbumPhotos(
          albumId: 37,
          userId: 4,
          forceRefresh: false,
        ),
      ).thenAnswer(
        (_) async => const PaginatedPhotos(
          items: <Photo>[Photo(id: 1), Photo(id: 2)],
          totalCount: 3,
          nextUrl: 'https://www.keepyourphoto.com/apidjrframework/photos/?page=2',
        ),
      );
      when(() => photoRepository.loadMoreAlbumPhotos(albumId: 37)).thenAnswer(
        (_) async => const PaginatedPhotos(
          items: <Photo>[Photo(id: 1), Photo(id: 2), Photo(id: 3)],
          totalCount: 3,
          nextUrl: null,
        ),
      );

      await viewModel.loadInitial();
      expect(viewModel.photos.map((p) => p.id), <int>[1, 2]);
      expect(viewModel.hasMore, isTrue);

      await Future.wait([
        viewModel.loadMore(),
        viewModel.loadMore(),
      ]);

      expect(viewModel.photos.map((p) => p.id), <int>[1, 2, 3]);
      expect(viewModel.hasMore, isFalse);
      verify(() => photoRepository.loadMoreAlbumPhotos(albumId: 37)).called(1);
    });
  });

  group('UploadViewModel', () {
    late _MockAuthRepository authRepository;
    late _MockAlbumRepository albumRepository;
    late _MockPhotoRepository photoRepository;
    late UploadViewModel viewModel;

    setUp(() {
      authRepository = _MockAuthRepository();
      albumRepository = _MockAlbumRepository();
      photoRepository = _MockPhotoRepository();

      when(() => authRepository.addListener(any())).thenReturn(null);
      when(() => authRepository.removeListener(any())).thenReturn(null);
      when(() => albumRepository.addListener(any())).thenReturn(null);
      when(() => albumRepository.removeListener(any())).thenReturn(null);
      when(() => authRepository.isAuthenticated).thenReturn(true);
      when(() => authRepository.currentUser).thenReturn(
        const User(id: 4, email: 'josep@keepyourphoto.com'),
      );
      when(() => albumRepository.addListener(any())).thenReturn(null);
      when(() => albumRepository.removeListener(any())).thenReturn(null);
      when(() => albumRepository.cachedAlbums).thenReturn(const <Album>[
        Album(id: 37, title: 'Estiu', userId: 4),
      ]);

      viewModel = UploadViewModel(
        authRepository: authRepository,
        albumRepository: albumRepository,
        photoRepository: photoRepository,
      );
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('deduplicates images and preserves unuploaded images on partial error',
        () async {
      viewModel.selectAlbum(37);
      viewModel.addImages(<XFile>[
        XFile('/tmp/1.jpg', name: '1.jpg'),
        XFile('/tmp/1.jpg', name: '1.jpg'),
        XFile('/tmp/2.jpg', name: '2.jpg'),
      ]);
      expect(viewModel.selectedImages.length, 2);

      when(
        () => photoRepository.uploadPhoto(
          albumId: 37,
          albumTitle: 'Estiu',
          filePath: '/tmp/1.jpg',
          fileName: '1.jpg',
          description: '',
        ),
      ).thenAnswer((_) async => const Photo(id: 10));
      when(
        () => photoRepository.uploadPhoto(
          albumId: 37,
          albumTitle: 'Estiu',
          filePath: '/tmp/2.jpg',
          fileName: '2.jpg',
          description: '',
        ),
      ).thenThrow(const StorageQuotaException());

      final success = await viewModel.uploadImages(description: '');

      expect(success, isFalse);
      expect(viewModel.uploadError, isA<StorageQuotaException>());
      expect(viewModel.uploadedCount, 1);
      expect(viewModel.selectedImages.map((f) => f.path), <String>['/tmp/2.jpg']);
    });
  });
}
