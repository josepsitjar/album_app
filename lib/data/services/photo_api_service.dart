import 'package:dio/dio.dart';
import 'package:keepyourphoto_app/data/models/paginated_photos_api_model.dart';
import 'package:keepyourphoto_app/data/models/photo_api_model.dart';
import 'package:keepyourphoto_app/data/services/dio_error_mapper.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/ui/core/config/app_config.dart';

/// Stateless HTTP service for fetching paginated album photos and uploading new photos.
class PhotoApiService {
  PhotoApiService({
    required Dio dio,
    String? baseUrl,
  })  : _dio = dio,
        _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  final Dio _dio;
  final String _baseUrl;

  Future<PaginatedPhotosApiModel> fetchAlbumPhotos({
    required int albumId,
    int? userId,
    int page = 1,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'photos/',
        queryParameters: <String, dynamic>{
          'page': page,
          'format': 'json',
          'querytext': 'null',
          'album': albumId,
          'user': ?userId,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const UnknownAppException(message: 'Empty photos response.');
      }
      return PaginatedPhotosApiModel.fromJson(data);
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownAppException(message: error.toString());
    }
  }

  Future<PaginatedPhotosApiModel> fetchNextPage(String nextUrl) async {
    try {
      final normalizedUrl = _normalizeNextUrl(nextUrl);
      final response = await _dio.getUri<Map<String, dynamic>>(
        Uri.parse(normalizedUrl),
      );
      final data = response.data;
      if (data == null) {
        throw const UnknownAppException(message: 'Empty next page response.');
      }
      return PaginatedPhotosApiModel.fromJson(data);
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownAppException(message: error.toString());
    }
  }

  Future<PhotoApiModel> uploadPhoto({
    required String filePath,
    required String fileName,
    required String albumTitle,
    required String description,
  }) async {
    try {
      final formData = FormData.fromMap(<String, dynamic>{
        'title': fileName,
        'image': await MultipartFile.fromFile(filePath, filename: fileName),
        'description': description,
        'album': albumTitle,
      });

      final response = await _dio.post<dynamic>(
        'photos/',
        data: formData,
        options: Options(contentType: Headers.multipartFormDataContentType),
      );

      final data = response.data;
      if (data is String && data.trim().toUpperCase() == 'NOT') {
        throw const StorageQuotaException();
      }
      if (data is! Map<String, dynamic>) {
        throw const UnknownAppException(message: 'Unexpected upload response.');
      }
      return PhotoApiModel.fromJson(data);
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownAppException(message: error.toString());
    }
  }

  String _normalizeNextUrl(String nextUrl) {
    final baseUri = Uri.parse(_baseUrl);
    final parsed = Uri.parse(nextUrl);

    if (!parsed.hasScheme) {
      return baseUri.resolveUri(parsed).toString();
    }

    // DRF behind reverse proxies can emit http:// in `next`; upgrade to https://
    // when the configured API base URL uses HTTPS on the same host.
    if (baseUri.scheme == 'https' &&
        parsed.scheme == 'http' &&
        parsed.host == baseUri.host) {
      return parsed.replace(scheme: 'https', port: null).toString();
    }

    return nextUrl;
  }
}
