import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/paginated_photos_api_model.dart';
import 'package:keepyourphoto_app/data/models/photo_api_model.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/photo_api_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockPhotoApiService extends Mock implements PhotoApiService {}

void main() {
  late _MockPhotoApiService apiService;
  late PhotoRepository repository;

  const baseUrl = 'https://www.keepyourphoto.com/apidjrframework/';
  const nextPageUrl =
      'https://www.keepyourphoto.com/apidjrframework/photos/?page=2&album=37';

  setUp(() {
    apiService = _MockPhotoApiService();
    repository = PhotoRepository(apiService: apiService, baseUrl: baseUrl);
  });

  group('PhotoRepository', () {
    test('caches initial page and appends deduplicated items on loadMore',
        () async {
      when(
        () => apiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).thenAnswer(
        (_) async => const PaginatedPhotosApiModel(
          count: 3,
          next: nextPageUrl,
          results: <PhotoApiModel>[
            PhotoApiModel(pk: 1, title: 'One'),
            PhotoApiModel(pk: 2, title: 'Two'),
          ],
        ),
      );
      when(() => apiService.fetchNextPage(nextPageUrl)).thenAnswer(
        (_) async => const PaginatedPhotosApiModel(
          count: 3,
          next: null,
          results: <PhotoApiModel>[
            PhotoApiModel(pk: 2, title: 'Two duplicate'),
            PhotoApiModel(pk: 3, title: 'Three'),
          ],
        ),
      );

      final page1 = await repository.getAlbumPhotos(albumId: 37, userId: 4);
      final cachedPage1 =
          await repository.getAlbumPhotos(albumId: 37, userId: 4);

      expect(page1.items.map((p) => p.id), <int>[1, 2]);
      expect(cachedPage1.hasMore, isTrue);
      verify(
        () => apiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).called(1);

      final combined = await repository.loadMoreAlbumPhotos(albumId: 37);
      expect(combined.items.map((p) => p.id), <int>[1, 2, 3]);
      expect(combined.hasMore, isFalse);

      repository.clear();
      expect(repository.getCachedAlbumPhotos(37), isNull);
    });

    test('uploadPhoto invalidates cached album photos', () async {
      when(
        () => apiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).thenAnswer(
        (_) async => const PaginatedPhotosApiModel(
          count: 1,
          results: <PhotoApiModel>[PhotoApiModel(pk: 1, title: 'One')],
        ),
      );
      when(
        () => apiService.uploadPhoto(
          filePath: '/tmp/a.jpg',
          fileName: 'a.jpg',
          albumTitle: 'Estiu',
          description: '',
        ),
      ).thenAnswer(
        (_) async => const PhotoApiModel(pk: 2, title: 'a.jpg', album: 37),
      );

      await repository.getAlbumPhotos(albumId: 37, userId: 4);
      expect(repository.getCachedAlbumPhotos(37), isNotNull);

      final uploaded = await repository.uploadPhoto(
        albumId: 37,
        albumTitle: 'Estiu',
        filePath: '/tmp/a.jpg',
        fileName: 'a.jpg',
        description: '',
      );

      expect(uploaded.id, 2);
      expect(repository.getCachedAlbumPhotos(37), isNull);
    });

    test('refreshes album photos automatically after cache TTL expires',
        () async {
      var currentTime = DateTime(2026, 11, 29, 10, 0);
      final ttlRepository = PhotoRepository(
        apiService: apiService,
        baseUrl: baseUrl,
        cacheTtl: const Duration(minutes: 8),
        now: () => currentTime,
      );
      when(
        () => apiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).thenAnswer(
        (_) async => const PaginatedPhotosApiModel(
          count: 1,
          results: <PhotoApiModel>[PhotoApiModel(pk: 1, title: 'One')],
        ),
      );

      await ttlRepository.getAlbumPhotos(albumId: 37, userId: 4);
      currentTime = currentTime.add(const Duration(minutes: 5));
      await ttlRepository.getAlbumPhotos(albumId: 37, userId: 4);
      verify(
        () => apiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).called(1);

      currentTime = currentTime.add(const Duration(minutes: 4));
      expect(ttlRepository.getCachedAlbumPhotos(37), isNull);
      await ttlRepository.getAlbumPhotos(albumId: 37, userId: 4);
      verify(
        () => apiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).called(1);
    });

    test('refreshLoadedAlbumPages refreshes all loaded pages and notifies listeners',
        () async {
      final baseTime = DateTime.utc(2026, 11, 29, 10, 0);
      var currentTime = baseTime;
      final exp1 =
          baseTime.add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/
              1000;
      final exp2 =
          baseTime.add(const Duration(minutes: 25)).millisecondsSinceEpoch ~/
              1000;

      var fetchCount = 0;
      var notifiedCount = 0;
      final pagedRepo = PhotoRepository(
        apiService: apiService,
        baseUrl: baseUrl,
        now: () => currentTime,
      )..addListener(() {
          notifiedCount++;
        });

      when(
        () => apiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).thenAnswer((_) async {
        fetchCount++;
        final exp = fetchCount == 1 ? exp1 : exp2;
        return PaginatedPhotosApiModel(
          count: 2,
          next: nextPageUrl,
          results: <PhotoApiModel>[
            PhotoApiModel(
              pk: 1,
              image:
                  'https://d28l2i457gg9h0.cloudfront.net/p1.jpg?Expires=$exp&Signature=a&Key-Pair-Id=K',
            ),
          ],
        );
      });
      when(() => apiService.fetchNextPage(nextPageUrl)).thenAnswer((_) async {
        final exp = fetchCount == 1 ? exp1 : exp2;
        return PaginatedPhotosApiModel(
          count: 2,
          next: null,
          results: <PhotoApiModel>[
            PhotoApiModel(
              pk: 2,
              image:
                  'https://d28l2i457gg9h0.cloudfront.net/p2.jpg?Expires=$exp&Signature=b&Key-Pair-Id=K',
            ),
          ],
        );
      });

      await pagedRepo.getAlbumPhotos(albumId: 37, userId: 4);
      await pagedRepo.loadMoreAlbumPhotos(albumId: 37);
      expect(pagedRepo.peekAlbumPhotos(37)?.items, hasLength(2));

      currentTime = baseTime.add(const Duration(minutes: 9, seconds: 30));
      expect(pagedRepo.isAlbumExpired(37), isTrue);

      await pagedRepo.refreshLoadedAlbumsIfExpired(userId: 4);
      final refreshedItems = pagedRepo.peekAlbumPhotos(37)!.items;
      expect(refreshedItems, hasLength(2));
      expect(refreshedItems[0].imageUrl, contains('Expires=$exp2'));
      expect(refreshedItems[1].imageUrl, contains('Expires=$exp2'));
      expect(notifiedCount, greaterThanOrEqualTo(3));
    });
  });
}
