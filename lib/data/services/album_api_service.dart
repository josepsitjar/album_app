import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:keepyourphoto_app/data/models/album_api_model.dart';
import 'package:keepyourphoto_app/data/services/dio_error_mapper.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';

/// Stateless HTTP service for fetching and creating user albums.
class AlbumApiService {
  AlbumApiService({
    required Dio dio,
    AssetBundle? assetBundle,
  })  : _dio = dio,
        _assetBundle = assetBundle ?? rootBundle;

  static const String defaultCoverAssetPath =
      'assets/images/default_album_cover.png';

  final Dio _dio;
  final AssetBundle _assetBundle;

  Future<List<AlbumApiModel>> fetchAlbums({int? userId}) async {
    try {
      final queryParams = <String, dynamic>{
        'format': 'json',
        'user': ?userId,
      };
      final response = await _dio.get<dynamic>(
        'albums/',
        queryParameters: queryParams,
      );
      final rawItems = _extractAlbumList(response.data);
      return rawItems
          .map(AlbumApiModel.fromJson)
          .toList(growable: false);
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownAppException(message: error.toString());
    }
  }

  Future<AlbumApiModel> createAlbum({
    required String title,
    required String description,
    int? userId,
    String? imagePath,
  }) async {
    try {
      final MultipartFile coverFile;
      if (imagePath != null && imagePath.isNotEmpty) {
        coverFile = await MultipartFile.fromFile(imagePath);
      } else {
        final byteData = await _assetBundle.load(defaultCoverAssetPath);
        coverFile = MultipartFile.fromBytes(
          byteData.buffer.asUint8List(),
          filename: 'default_album_cover.png',
          contentType: DioMediaType('image', 'png'),
        );
      }

      final formData = FormData.fromMap(<String, dynamic>{
        'title': title,
        'description': description,
        if (userId != null) 'user': userId.toString(),
        'image': coverFile,
      });

      final response = await _dio.post<Map<String, dynamic>>(
        'albums/',
        data: formData,
        options: Options(contentType: Headers.multipartFormDataContentType),
      );
      final data = response.data;
      if (data == null) {
        throw const UnknownAppException(message: 'Empty create album response.');
      }
      return AlbumApiModel.fromJson(data);
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownAppException(message: error.toString());
    }
  }

  List<Map<String, dynamic>> _extractAlbumList(dynamic data) {
    if (data is List<dynamic>) {
      return data.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    if (data is Map<String, dynamic> && data['results'] is List<dynamic>) {
      return (data['results'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    }
    throw const UnknownAppException(message: 'Unexpected albums payload.');
  }
}
