import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/services/photo_api_service.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';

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
  const baseUrl = 'https://www.keepyourphoto.com/apidjrframework/';

  test('fetchAlbumPhotos sends expected DRF query parameters', () async {
    RequestOptions? captured;
    final dio = Dio(BaseOptions(baseUrl: baseUrl))
      ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
        captured = options;
        return _jsonResponse(
          <String, dynamic>{
            'count': 1,
            'next': null,
            'previous': null,
            'results': <Map<String, dynamic>>[
              <String, dynamic>{'pk': 10, 'album': 37},
            ],
          },
          200,
        );
      });

    final service = PhotoApiService(dio: dio, baseUrl: baseUrl);
    final result = await service.fetchAlbumPhotos(
      albumId: 37,
      userId: 4,
      page: 1,
    );

    expect(result.count, 1);
    expect(result.results.single.pk, 10);
    expect(captured?.path, 'photos/');
    expect(captured?.queryParameters, <String, dynamic>{
      'page': 1,
      'format': 'json',
      'querytext': 'null',
      'album': 37,
      'user': 4,
    });
  });

  test('fetchNextPage upgrades http scheme to https on matching API host',
      () async {
    Uri? capturedUri;
    final dio = Dio(BaseOptions(baseUrl: baseUrl))
      ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
        capturedUri = options.uri;
        return _jsonResponse(
          <String, dynamic>{
            'count': 2,
            'next': null,
            'previous': null,
            'results': <Map<String, dynamic>>[
              <String, dynamic>{'pk': 11, 'album': 37},
            ],
          },
          200,
        );
      });

    final service = PhotoApiService(dio: dio, baseUrl: baseUrl);
    await service.fetchNextPage(
      'http://www.keepyourphoto.com/apidjrframework/photos/?page=2&album=37',
    );

    expect(capturedUri?.scheme, 'https');
    expect(capturedUri?.host, 'www.keepyourphoto.com');
    expect(capturedUri?.queryParameters['page'], '2');
  });

  test('uploadPhoto posts multipart FormData with album title', () async {
    final tempDir = Directory.systemTemp.createTempSync('kyp_upload_test_');
    addTearDown(() => tempDir.deleteSync(recursive: true));
    final tempFile = File('${tempDir.path}/beach.jpg')
      ..writeAsBytesSync(<int>[1, 2, 3, 4]);

    RequestOptions? captured;
    final dio = Dio(BaseOptions(baseUrl: baseUrl))
      ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
        captured = options;
        return _jsonResponse(
          <String, dynamic>{
            'pk': 55,
            'title': 'beach.jpg',
            'description': 'Summer',
            'album': 37,
          },
          201,
        );
      });

    final service = PhotoApiService(dio: dio, baseUrl: baseUrl);
    final created = await service.uploadPhoto(
      filePath: tempFile.path,
      fileName: 'beach.jpg',
      albumTitle: 'Estiu',
      description: 'Summer',
    );

    expect(created.pk, 55);
    expect(captured?.path, 'photos/');
    expect(captured?.method, 'POST');
    final formData = captured?.data as FormData;
    expect(
      Map.fromEntries(formData.fields),
      <String, String>{
        'title': 'beach.jpg',
        'description': 'Summer',
        'album': 'Estiu',
      },
    );
    expect(formData.files.single.key, 'image');
  });

  test('uploadPhoto throws StorageQuotaException when backend returns NOT',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('kyp_quota_test_');
    addTearDown(() => tempDir.deleteSync(recursive: true));
    final tempFile = File('${tempDir.path}/photo.jpg')
      ..writeAsBytesSync(<int>[1, 2, 3]);

    final dio = Dio(BaseOptions(baseUrl: baseUrl))
      ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
        return _jsonResponse('NOT', 200);
      });

    final service = PhotoApiService(dio: dio, baseUrl: baseUrl);

    await expectLater(
      service.uploadPhoto(
        filePath: tempFile.path,
        fileName: 'photo.jpg',
        albumTitle: 'Estiu',
        description: '',
      ),
      throwsA(isA<StorageQuotaException>()),
    );
  });
}
