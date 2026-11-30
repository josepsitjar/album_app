import 'package:dio/dio.dart';
import 'package:keepyourphoto_app/data/models/token_response_api_model.dart';
import 'package:keepyourphoto_app/data/models/user_info_api_model.dart';
import 'package:keepyourphoto_app/data/services/dio_error_mapper.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/domain/models/auth_token.dart';

/// Stateless HTTP service communicating with Django auth and profile endpoints.
class AuthApiService {
  AuthApiService({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<AuthToken> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'api-token-auth/',
        data: <String, String>{
          'username': username,
          'password': password,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const UnknownAppException(message: 'Empty token response.');
      }
      final apiModel = TokenResponseApiModel.fromJson(data);
      final extra = await _fetchLoginIdentity(
        username: username,
        password: password,
      );
      return AuthToken(
        token: apiModel.token,
        userId: extra.userId,
        email: extra.email,
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownAppException(message: error.toString());
    }
  }

  /// Queries `accounts/login` after `api-token-auth/` succeeds to obtain the
  /// numeric `user_id` required by `/albums/`. Degrades safely if unavailable.
  Future<({int? userId, String? email})> _fetchLoginIdentity({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'accounts/login',
        data: <String, String>{
          'username': username,
          'password': password,
        },
      );
      final data = response.data;
      if (data == null) {
        return (userId: null, email: null);
      }
      final rawId = data['user_id'];
      final userId = rawId is int
          ? rawId
          : (rawId is String ? int.tryParse(rawId) : null);
      final email = data['email'] is String ? data['email'] as String : null;
      return (userId: userId, email: email);
    } catch (_) {
      return (userId: null, email: null);
    }
  }

  Future<UserInfoApiModel> fetchUserInfo() async {
    try {
      final response = await _dio.get<dynamic>('userinfo/');
      final jsonMap = _extractSingleObject(response.data);
      return UserInfoApiModel.fromJson(jsonMap);
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownAppException(message: error.toString());
    }
  }

  Map<String, dynamic> _extractSingleObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data.containsKey('results') && data['results'] is List<dynamic>) {
        final results = data['results'] as List<dynamic>;
        if (results.isNotEmpty && results.first is Map<String, dynamic>) {
          return results.first as Map<String, dynamic>;
        }
      }
      return data;
    }
    if (data is List<dynamic> &&
        data.isNotEmpty &&
        data.first is Map<String, dynamic>) {
      return data.first as Map<String, dynamic>;
    }
    throw const UnknownAppException(message: 'Unexpected userinfo payload.');
  }
}
