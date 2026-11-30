import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/services/auth_interceptor.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/domain/models/auth_token.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorageService extends Mock implements SecureStorageService {}

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _AdapterHandler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      _handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  late _MockSecureStorageService storage;
  late Dio apiDio;
  late bool sessionExpiredCalled;

  setUp(() {
    storage = _MockSecureStorageService();
    sessionExpiredCalled = false;
    apiDio = Dio(
      BaseOptions(
        baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
      ),
    )..interceptors.add(
        AuthInterceptor(
          storageService: storage,
          onSessionExpired: () => sessionExpiredCalled = true,
        ),
      );
  });

  test('injects Token header on protected endpoints and skips login endpoint',
      () async {
    when(() => storage.readToken()).thenAnswer(
      (_) async => const AuthToken(token: 'token-abc'),
    );

    String? userinfoAuth;
    String? loginAuth;

    apiDio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
      if (options.path == 'userinfo/') {
        userinfoAuth = options.headers['Authorization'] as String?;
        return _jsonResponse(<String, dynamic>{'email': 'a@b.com'}, 200);
      }
      loginAuth = options.headers['Authorization'] as String?;
      return _jsonResponse(<String, dynamic>{'token': 'token-abc'}, 200);
    });

    await apiDio.get<dynamic>('userinfo/');
    await apiDio.post<dynamic>('api-token-auth/', data: <String, String>{});

    expect(userinfoAuth, 'Token token-abc');
    expect(loginAuth, isNull);
  });

  test('clears token and triggers onSessionExpired on 401 response', () async {
    when(() => storage.readToken()).thenAnswer(
      (_) async => const AuthToken(token: 'revoked-token'),
    );
    when(() => storage.clearToken()).thenAnswer((_) async {});

    apiDio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
      return _jsonResponse(<String, dynamic>{'detail': 'Invalid token.'}, 401);
    });

    await expectLater(
      apiDio.get<dynamic>('userinfo/'),
      throwsA(isA<DioException>()),
    );

    verify(() => storage.clearToken()).called(1);
    expect(sessionExpiredCalled, isTrue);
  });
}
