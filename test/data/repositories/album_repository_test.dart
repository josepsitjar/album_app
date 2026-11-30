import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/album_api_model.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/services/album_api_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockAlbumApiService extends Mock implements AlbumApiService {}

void main() {
  late _MockAlbumApiService apiService;
  late AlbumRepository repository;

  const baseUrl = 'https://www.keepyourphoto.com/apidjrframework/';
  const sampleApiAlbum = AlbumApiModel(
    pk: 37,
    title: 'Estiu',
    description: 'Fotos',
    user: 4,
    photos: <int>[1, 2],
    image: 'https://d28l2i457gg9h0.cloudfront.net/cover.jpeg',
  );

  setUp(() {
    apiService = _MockAlbumApiService();
    repository = AlbumRepository(apiService: apiService, baseUrl: baseUrl);
  });

  group('AlbumRepository', () {
    test('caches fetched albums unless forceRefresh is true', () async {
      when(() => apiService.fetchAlbums(userId: 4))
          .thenAnswer((_) async => <AlbumApiModel>[sampleApiAlbum]);

      final first = await repository.getAlbums(userId: 4);
      final second = await repository.getAlbums(userId: 4);

      expect(first, hasLength(1));
      expect(second.first.id, 37);
      verify(() => apiService.fetchAlbums(userId: 4)).called(1);

      await repository.getAlbums(userId: 4, forceRefresh: true);
      verify(() => apiService.fetchAlbums(userId: 4)).called(1);
    });

    test('createAlbum appends created album to cache and clear resets cache',
        () async {
      when(() => apiService.fetchAlbums(userId: 4))
          .thenAnswer((_) async => <AlbumApiModel>[sampleApiAlbum]);
      when(
        () => apiService.createAlbum(
          title: 'Nou',
          description: 'Desc',
          userId: 4,
          imagePath: null,
        ),
      ).thenAnswer(
        (_) async => const AlbumApiModel(
          pk: 38,
          title: 'Nou',
          description: 'Desc',
          user: 4,
        ),
      );

      await repository.getAlbums(userId: 4);
      final created = await repository.createAlbum(
        title: 'Nou',
        description: 'Desc',
        userId: 4,
      );

      expect(created.id, 38);
      final cached = await repository.getAlbums(userId: 4);
      expect(cached.map((a) => a.id), <int>[37, 38]);

      repository.clear();
      await repository.getAlbums(userId: 4);
      verify(() => apiService.fetchAlbums(userId: 4)).called(2);
    });

    test('refreshes albums automatically after cache TTL expires', () async {
      var currentTime = DateTime(2026, 11, 29, 10, 0);
      final ttlRepository = AlbumRepository(
        apiService: apiService,
        baseUrl: baseUrl,
        cacheTtl: const Duration(minutes: 8),
        now: () => currentTime,
      );
      when(() => apiService.fetchAlbums(userId: 4))
          .thenAnswer((_) async => <AlbumApiModel>[sampleApiAlbum]);

      await ttlRepository.getAlbums(userId: 4);
      currentTime = currentTime.add(const Duration(minutes: 5));
      await ttlRepository.getAlbums(userId: 4);
      verify(() => apiService.fetchAlbums(userId: 4)).called(1);

      currentTime = currentTime.add(const Duration(minutes: 4));
      await ttlRepository.getAlbums(userId: 4);
      verify(() => apiService.fetchAlbums(userId: 4)).called(1);
    });

    test('treats cache as expired when a signed cover URL expires early',
        () async {
      final baseTime = DateTime.utc(2026, 11, 29, 10, 0);
      var currentTime = baseTime;
      final soonExpires = baseTime
          .add(const Duration(minutes: 3))
          .millisecondsSinceEpoch ~/
          1000;
      final freshExpires = baseTime
          .add(const Duration(minutes: 15))
          .millisecondsSinceEpoch ~/
          1000;

      var callCount = 0;
      final ttlRepository = AlbumRepository(
        apiService: apiService,
        baseUrl: baseUrl,
        cacheTtl: const Duration(minutes: 8),
        now: () => currentTime,
      );
      when(() => apiService.fetchAlbums(userId: 4)).thenAnswer((_) async {
        callCount++;
        final exp = callCount == 1 ? soonExpires : freshExpires;
        return <AlbumApiModel>[
          AlbumApiModel(
            pk: 37,
            title: 'Estiu',
            user: 4,
            image:
                'https://d28l2i457gg9h0.cloudfront.net/cover.jpg?Expires=$exp&Signature=sig&Key-Pair-Id=K1',
          ),
        ];
      });

      await ttlRepository.getAlbums(userId: 4);
      expect(ttlRepository.isCacheExpired, isFalse);

      // Advance 2m10s -> within 60s buffer of the 3m Expires timestamp
      currentTime = baseTime.add(const Duration(minutes: 2, seconds: 10));
      expect(ttlRepository.isCacheExpired, isTrue);

      await ttlRepository.refreshIfExpired(userId: 4);
      expect(callCount, 2);
      expect(ttlRepository.isCacheExpired, isFalse);
    });
  });
}
