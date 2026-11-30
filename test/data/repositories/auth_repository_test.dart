import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/user_info_api_model.dart';
import 'package:keepyourphoto_app/data/repositories/auth_repository.dart';
import 'package:keepyourphoto_app/data/services/auth_api_service.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/domain/models/auth_token.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthApiService extends Mock implements AuthApiService {}

class _MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late _MockAuthApiService apiService;
  late _MockSecureStorageService storageService;
  late AuthRepository repository;

  const sampleToken = AuthToken(token: 'drf-token-123');
  const sampleUserInfo = UserInfoApiModel(
    email: 'josep@keepyourphoto.com',
    birthDate: '1990-01-01',
    paid: true,
    contractedSize: 100,
  );

  setUpAll(() {
    registerFallbackValue(sampleToken);
  });

  setUp(() {
    apiService = _MockAuthApiService();
    storageService = _MockSecureStorageService();
    repository = AuthRepository(
      apiService: apiService,
      storageService: storageService,
    );
  });

  group('AuthRepository', () {
    test('restoreSession leaves unauthenticated when no token is stored',
        () async {
      when(() => storageService.readToken()).thenAnswer((_) async => null);

      await repository.restoreSession();

      expect(repository.isInitializing, isFalse);
      expect(repository.isAuthenticated, isFalse);
      expect(repository.currentUser, isNull);
      verifyNever(() => apiService.fetchUserInfo());
    });

    test('restoreSession authenticates user when stored token is valid',
        () async {
      when(() => storageService.readToken())
          .thenAnswer((_) async => sampleToken);
      when(() => storageService.readUsername())
          .thenAnswer((_) async => 'josep@keepyourphoto.com');
      when(() => storageService.readUserId()).thenAnswer((_) async => 4);
      when(() => apiService.fetchUserInfo())
          .thenAnswer((_) async => sampleUserInfo);

      await repository.restoreSession();

      expect(repository.isInitializing, isFalse);
      expect(repository.isAuthenticated, isTrue);
      expect(repository.currentUser?.id, 4);
      expect(repository.currentUser?.displayName, 'josep@keepyourphoto.com');
    });

    test('restoreSession clears token on AuthException', () async {
      when(() => storageService.readToken())
          .thenAnswer((_) async => sampleToken);
      when(() => storageService.readUsername())
          .thenAnswer((_) async => 'josep@keepyourphoto.com');
      when(() => storageService.readUserId()).thenAnswer((_) async => 4);
      when(() => apiService.fetchUserInfo())
          .thenThrow(const AuthException(statusCode: 401));
      when(() => storageService.clearToken()).thenAnswer((_) async {});

      await repository.restoreSession();

      expect(repository.isInitializing, isFalse);
      expect(repository.isAuthenticated, isFalse);
      verify(() => storageService.clearToken()).called(1);
    });

    test('login saves token, fetches userinfo, and updates currentUser',
        () async {
      when(
        () => apiService.login(
          username: 'josep@keepyourphoto.com',
          password: 'secret',
        ),
      ).thenAnswer((_) async => sampleToken);
      when(() => storageService.saveToken(sampleToken))
          .thenAnswer((_) async {});
      when(() => storageService.saveUsername('josep@keepyourphoto.com'))
          .thenAnswer((_) async {});
      when(() => apiService.fetchUserInfo()).thenAnswer(
        (_) async => const UserInfoApiModel(paid: true),
      );

      final user = await repository.login(
        username: 'josep@keepyourphoto.com',
        password: 'secret',
      );

      expect(user.displayName, 'josep@keepyourphoto.com');
      expect(repository.isAuthenticated, isTrue);
      verify(() => storageService.saveToken(sampleToken)).called(1);
      verify(() => storageService.saveUsername('josep@keepyourphoto.com'))
          .called(1);
    });

    test('login clears token if fetchUserInfo fails', () async {
      when(
        () => apiService.login(
          username: 'josep@keepyourphoto.com',
          password: 'secret',
        ),
      ).thenAnswer((_) async => sampleToken);
      when(() => storageService.saveToken(sampleToken))
          .thenAnswer((_) async {});
      when(() => storageService.saveUsername('josep@keepyourphoto.com'))
          .thenAnswer((_) async {});
      when(() => apiService.fetchUserInfo())
          .thenThrow(const NetworkException());
      when(() => storageService.clearToken()).thenAnswer((_) async {});

      await expectLater(
        repository.login(
          username: 'josep@keepyourphoto.com',
          password: 'secret',
        ),
        throwsA(isA<NetworkException>()),
      );

      expect(repository.isAuthenticated, isFalse);
      verify(() => storageService.clearToken()).called(1);
    });

    test('logout clears token and resets authenticated state', () async {
      when(() => storageService.clearToken()).thenAnswer((_) async {});

      await repository.logout();

      expect(repository.isAuthenticated, isFalse);
      expect(repository.currentUser, isNull);
      verify(() => storageService.clearToken()).called(1);
    });

    test('logout and handleSessionExpired invoke onSessionCleared callback',
        () async {
      var clearedCount = 0;
      final repoWithCacheHook = AuthRepository(
        apiService: apiService,
        storageService: storageService,
        onSessionCleared: () async {
          clearedCount++;
        },
      );
      when(() => storageService.clearToken()).thenAnswer((_) async {});
      when(
        () => apiService.login(
          username: 'josep@keepyourphoto.com',
          password: 'secret',
        ),
      ).thenAnswer((_) async => sampleToken);
      when(() => storageService.saveToken(sampleToken))
          .thenAnswer((_) async {});
      when(() => storageService.saveUsername('josep@keepyourphoto.com'))
          .thenAnswer((_) async {});
      when(() => apiService.fetchUserInfo()).thenAnswer(
        (_) async => const UserInfoApiModel(paid: true),
      );

      await repoWithCacheHook.login(
        username: 'josep@keepyourphoto.com',
        password: 'secret',
      );
      repoWithCacheHook.handleSessionExpired();
      await Future<void>.delayed(Duration.zero);
      expect(clearedCount, 1);

      await repoWithCacheHook.logout();
      expect(clearedCount, 2);
      expect(repoWithCacheHook.isAuthenticated, isFalse);
    });
  });
}
