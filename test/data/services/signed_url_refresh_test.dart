import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/album_api_model.dart';
import 'package:keepyourphoto_app/data/models/paginated_photos_api_model.dart';
import 'package:keepyourphoto_app/data/models/photo_api_model.dart';
import 'package:keepyourphoto_app/data/repositories/album_repository.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/repositories/photo_repository.dart';
import 'package:keepyourphoto_app/data/services/album_api_service.dart';
import 'package:keepyourphoto_app/data/services/authenticated_cache_manager.dart';
import 'package:keepyourphoto_app/data/services/photo_api_service.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/data/services/signed_url_refresh_coordinator.dart';
import 'package:keepyourphoto_app/domain/models/auth_token.dart';
import 'package:keepyourphoto_app/domain/models/user.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorageService extends Mock implements SecureStorageService {}

class _MockFileService extends Mock implements FileService {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAlbumApiService extends Mock implements AlbumApiService {}

class _MockPhotoApiService extends Mock implements PhotoApiService {}

class _FakeFileServiceResponse implements FileServiceResponse {
  _FakeFileServiceResponse(this.statusCode);

  @override
  final int statusCode;

  @override
  Stream<List<int>> get content => const Stream<List<int>>.empty();

  @override
  int? get contentLength => 0;

  @override
  String? get eTag => null;

  @override
  String get fileExtension => '.jpg';

  @override
  DateTime get validTill => DateTime.now().add(const Duration(days: 1));
}

void main() {
  group('SignedUrlHelper expiration parsing', () {
    test('parses CloudFront Expires query parameter', () {
      final now = DateTime.utc(2026, 11, 29, 10, 0);
      final expiredEpoch =
          now.subtract(const Duration(seconds: 10)).millisecondsSinceEpoch ~/
              1000;
      final soonEpoch =
          now.add(const Duration(seconds: 45)).millisecondsSinceEpoch ~/ 1000;
      final validEpoch =
          now.add(const Duration(minutes: 5)).millisecondsSinceEpoch ~/ 1000;

      expect(
        isSignedUrlExpiredOrExpiring(
          'https://d28l2i457gg9h0.cloudfront.net/img.jpg?Expires=$expiredEpoch&Signature=a&Key-Pair-Id=k',
          now: now,
        ),
        isTrue,
      );
      expect(
        isSignedUrlExpiredOrExpiring(
          'https://d28l2i457gg9h0.cloudfront.net/img.jpg?Expires=$soonEpoch&Signature=a&Key-Pair-Id=k',
          now: now,
        ),
        isTrue,
      );
      expect(
        isSignedUrlExpiredOrExpiring(
          'https://d28l2i457gg9h0.cloudfront.net/img.jpg?Expires=$validEpoch&Signature=a&Key-Pair-Id=k',
          now: now,
        ),
        isFalse,
      );
    });

    test('parses S3 v4 X-Amz-Date and X-Amz-Expires parameters', () {
      final now = DateTime.utc(2026, 11, 29, 10, 10);
      const url =
          'https://bucket.s3.amazonaws.com/p.jpg?X-Amz-Date=20261129T100000Z&X-Amz-Expires=600&X-Amz-Signature=sig';

      expect(extractSignedUrlExpiration(url), DateTime.utc(2026, 11, 29, 10, 10));
      expect(isSignedUrlExpiredOrExpiring(url, now: now), isTrue);
      expect(
        isSignedUrlExpiredOrExpiring(
          url,
          now: DateTime.utc(2026, 11, 29, 10, 5),
        ),
        isFalse,
      );
    });

    test('treats unsigned URLs as non-expiring', () {
      expect(
        isSignedUrlExpiredOrExpiring(
          'https://www.keepyourphoto.com/media/photos/1.jpg',
        ),
        isFalse,
      );
    });
  });

  group('AuthenticatedHttpFileService', () {
    late _MockSecureStorageService storageService;
    late _MockFileService innerFileService;

    setUp(() {
      storageService = _MockSecureStorageService();
      innerFileService = _MockFileService();
    });

    test('refreshes expiring CloudFront URL proactively before fetching',
        () async {
      final now = DateTime.utc(2026, 11, 29, 10, 10);
      final expiredEpoch =
          now.subtract(const Duration(seconds: 30)).millisecondsSinceEpoch ~/
              1000;
      final freshEpoch =
          now.add(const Duration(minutes: 9)).millisecondsSinceEpoch ~/ 1000;

      final oldUrl =
          'https://d28l2i457gg9h0.cloudfront.net/photo.jpg?Expires=$expiredEpoch&Signature=old&Key-Pair-Id=k';
      final freshUrl =
          'https://d28l2i457gg9h0.cloudfront.net/photo.jpg?Expires=$freshEpoch&Signature=new&Key-Pair-Id=k';

      var refreshCalls = 0;
      when(
        () => innerFileService.get(freshUrl, headers: const <String, String>{}),
      ).thenAnswer((_) async => _FakeFileServiceResponse(200));

      final service = AuthenticatedHttpFileService(
        storageService: storageService,
        apiHost: 'www.keepyourphoto.com',
        innerFileService: innerFileService,
        now: () => now,
        refreshSignedUrl: (url) async {
          refreshCalls++;
          return freshUrl;
        },
      );

      final response = await service.get(oldUrl);
      expect(response.statusCode, 200);
      expect(refreshCalls, 1);
      verifyNever(() => innerFileService.get(oldUrl, headers: any(named: 'headers')));
      verifyNever(() => storageService.readToken());
    });

    test('retries once on 403 rejection and isolates token header to API host',
        () async {
      final now = DateTime.utc(2026, 11, 29, 10, 0);
      final validEpoch =
          now.add(const Duration(minutes: 8)).millisecondsSinceEpoch ~/ 1000;
      final freshEpoch =
          now.add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/ 1000;

      final rejectedUrl =
          'https://d28l2i457gg9h0.cloudfront.net/photo.jpg?Expires=$validEpoch&Signature=old&Key-Pair-Id=k';
      final freshUrl =
          'https://d28l2i457gg9h0.cloudfront.net/photo.jpg?Expires=$freshEpoch&Signature=new&Key-Pair-Id=k';

      when(
        () => innerFileService.get(rejectedUrl, headers: const <String, String>{}),
      ).thenAnswer((_) async => _FakeFileServiceResponse(403));
      when(
        () => innerFileService.get(freshUrl, headers: const <String, String>{}),
      ).thenAnswer((_) async => _FakeFileServiceResponse(200));

      var refreshCalls = 0;
      final service = AuthenticatedHttpFileService(
        storageService: storageService,
        apiHost: 'www.keepyourphoto.com',
        innerFileService: innerFileService,
        now: () => now,
        refreshSignedUrl: (url) async {
          refreshCalls++;
          return freshUrl;
        },
      );

      final response = await service.get(rejectedUrl);
      expect(response.statusCode, 200);
      expect(refreshCalls, 1);

      const apiImageUrl = 'https://www.keepyourphoto.com/apidjrframework/img/1.jpg';
      when(() => storageService.readToken()).thenAnswer(
        (_) async => const AuthToken(token: 'secret-token'),
      );
      when(
        () => innerFileService.get(
          apiImageUrl,
          headers: const <String, String>{
            'Authorization': 'Token secret-token',
          },
        ),
      ).thenAnswer((_) async => _FakeFileServiceResponse(200));

      final apiResponse = await service.get(apiImageUrl);
      expect(apiResponse.statusCode, 200);
    });
  });

  group('SignedUrlRefreshCoordinator', () {
    late _MockAuthRepository authRepository;
    late _MockAlbumApiService albumApiService;
    late _MockPhotoApiService photoApiService;
    late AlbumRepository albumRepository;
    late PhotoRepository photoRepository;

    setUp(() {
      authRepository = _MockAuthRepository();
      albumApiService = _MockAlbumApiService();
      photoApiService = _MockPhotoApiService();

      when(() => authRepository.isAuthenticated).thenReturn(true);
      when(() => authRepository.currentUser).thenReturn(
        const User(id: 4, email: 'josep@keepyourphoto.com'),
      );
    });

    test('deduplicates concurrent expired photo refreshes into one API call',
        () async {
      final baseTime = DateTime.utc(2026, 11, 29, 10, 0);
      var currentTime = baseTime;
      final oldExp =
          baseTime.add(const Duration(minutes: 5)).millisecondsSinceEpoch ~/
              1000;
      final newExp =
          baseTime.add(const Duration(minutes: 25)).millisecondsSinceEpoch ~/
              1000;

      albumRepository = AlbumRepository(
        apiService: albumApiService,
        now: () => currentTime,
      );
      photoRepository = PhotoRepository(
        apiService: photoApiService,
        now: () => currentTime,
      );

      var fetchCount = 0;
      when(
        () => photoApiService.fetchAlbumPhotos(albumId: 37, userId: 4, page: 1),
      ).thenAnswer((_) async {
        fetchCount++;
        if (fetchCount == 2) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        final exp = fetchCount == 1 ? oldExp : newExp;
        return PaginatedPhotosApiModel(
          count: 2,
          results: <PhotoApiModel>[
            PhotoApiModel(
              pk: 1,
              image:
                  'https://d28l2i457gg9h0.cloudfront.net/p1.jpg?Expires=$exp&Signature=s$fetchCount&Key-Pair-Id=K',
            ),
            PhotoApiModel(
              pk: 2,
              image:
                  'https://d28l2i457gg9h0.cloudfront.net/p2.jpg?Expires=$exp&Signature=s$fetchCount&Key-Pair-Id=K',
            ),
          ],
        );
      });

      await photoRepository.getAlbumPhotos(albumId: 37, userId: 4);
      currentTime = baseTime.add(const Duration(minutes: 12));

      final coordinator = SignedUrlRefreshCoordinator(
        authRepository: authRepository,
        albumRepository: albumRepository,
        photoRepository: photoRepository,
        now: () => currentTime,
      );

      final results = await Future.wait<String?>(<Future<String?>>[
        coordinator.resolveFreshUrl(
          'https://d28l2i457gg9h0.cloudfront.net/p1.jpg?Expires=$oldExp&Signature=s1&Key-Pair-Id=K',
        ),
        coordinator.resolveFreshUrl(
          'https://d28l2i457gg9h0.cloudfront.net/p2.jpg?Expires=$oldExp&Signature=s1&Key-Pair-Id=K',
        ),
        coordinator.resolveFreshUrl(
          'https://d28l2i457gg9h0.cloudfront.net/p1.jpg?Expires=$oldExp&Signature=s1&Key-Pair-Id=K',
        ),
      ]);

      expect(fetchCount, 2);
      expect(results[0], contains('Expires=$newExp'));
      expect(results[1], contains('Expires=$newExp'));
      expect(results[2], contains('Expires=$newExp'));
    });

    test('applies failure cooldown when refresh fails offline', () async {
      final baseTime = DateTime.utc(2026, 11, 29, 10, 0);
      var currentTime = baseTime;
      final oldExp =
          baseTime.add(const Duration(minutes: 5)).millisecondsSinceEpoch ~/
              1000;

      albumRepository = AlbumRepository(
        apiService: albumApiService,
        now: () => currentTime,
      );
      photoRepository = PhotoRepository(
        apiService: photoApiService,
        now: () => currentTime,
      );

      var fetchCount = 0;
      when(() => albumApiService.fetchAlbums(userId: 4)).thenAnswer((_) async {
        fetchCount++;
        if (fetchCount == 1) {
          return <AlbumApiModel>[
            AlbumApiModel(
              pk: 37,
              title: 'Estiu',
              user: 4,
              image:
                  'https://d28l2i457gg9h0.cloudfront.net/cover.jpg?Expires=$oldExp&Signature=s1&Key-Pair-Id=K',
            ),
          ];
        }
        throw Exception('Offline');
      });

      await albumRepository.getAlbums(userId: 4);
      currentTime = baseTime.add(const Duration(minutes: 10));

      final coordinator = SignedUrlRefreshCoordinator(
        authRepository: authRepository,
        albumRepository: albumRepository,
        photoRepository: photoRepository,
        failureCooldown: const Duration(seconds: 15),
        now: () => currentTime,
      );

      final expiredCover =
          'https://d28l2i457gg9h0.cloudfront.net/cover.jpg?Expires=$oldExp&Signature=s1&Key-Pair-Id=K';
      expect(await coordinator.resolveFreshUrl(expiredCover), isNull);
      expect(await coordinator.resolveFreshUrl(expiredCover), isNull);
      // Still within 15s cooldown -> second call did not hit fetchAlbums again
      expect(fetchCount, 2);
    });
  });
}
