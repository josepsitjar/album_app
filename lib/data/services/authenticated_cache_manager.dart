import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:keepyourphoto_app/data/services/secure_storage_service.dart';
import 'package:keepyourphoto_app/data/services/signed_url_helper.dart';
import 'package:keepyourphoto_app/ui/core/config/app_config.dart';

export 'package:keepyourphoto_app/data/services/signed_url_helper.dart'
    show
        extractSignedUrlExpiration,
        isSignedUrlExpiredOrExpiring,
        stableImageCacheKey;

typedef SignedUrlRefresher = Future<String?> Function(String expiredUrl);

/// Cache manager that injects `Authorization: Token` only for first-party
/// API image URLs, leaves signed CloudFront/S3 URLs untouched, refreshes
/// expired signed URLs transparently, and keeps disk storage tightly bounded.
class AuthenticatedCacheManager extends CacheManager with ImageCacheManager {
  AuthenticatedCacheManager({
    required SecureStorageService storageService,
    String? apiBaseUrl,
    Duration stalePeriod = defaultStalePeriod,
    int maxNrOfCacheObjects = defaultMaxCacheObjects,
    SignedUrlRefresher? refreshSignedUrl,
    FileService? innerFileService,
  }) : super(
          Config(
            _cacheKey,
            stalePeriod: stalePeriod,
            maxNrOfCacheObjects: maxNrOfCacheObjects,
            fileService: AuthenticatedHttpFileService(
              storageService: storageService,
              apiHost: Uri.parse(apiBaseUrl ?? AppConfig.apiBaseUrl).host,
              refreshSignedUrl: refreshSignedUrl,
              innerFileService: innerFileService,
            ),
          ),
        );

  static const String _cacheKey = 'keepyourphoto_image_cache';
  static const Duration defaultStalePeriod = Duration(days: 2);
  static const int defaultMaxCacheObjects = 100;
}

/// [FileService] that attaches DRF auth headers only to first-party API
/// URLs and refreshes expiring or 403-rejected CloudFront/S3 signed URLs.
class AuthenticatedHttpFileService extends FileService {
  AuthenticatedHttpFileService({
    required SecureStorageService storageService,
    required String apiHost,
    SignedUrlRefresher? refreshSignedUrl,
    FileService? innerFileService,
    DateTime Function()? now,
  })  : _storageService = storageService,
        _apiHost = apiHost,
        _refreshSignedUrl = refreshSignedUrl,
        _innerFileService = innerFileService ?? HttpFileService(),
        _now = now ?? DateTime.now;

  final SecureStorageService _storageService;
  final String _apiHost;
  final SignedUrlRefresher? _refreshSignedUrl;
  final FileService _innerFileService;
  final DateTime Function() _now;

  Future<FileServiceResponse> _fetchWithAuthHeader(
    String targetUrl,
    Map<String, String>? headers,
  ) async {
    final uri = Uri.tryParse(targetUrl);
    final mergedHeaders = <String, String>{...?headers};
    if (uri != null && uri.host == _apiHost) {
      final token = await _storageService.readToken();
      if (token != null && token.token.isNotEmpty) {
        mergedHeaders['Authorization'] = 'Token ${token.token}';
      }
    }
    return _innerFileService.get(targetUrl, headers: mergedHeaders);
  }

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    var effectiveUrl = url;
    var attemptedRefresh = false;

    if (_refreshSignedUrl != null &&
        isSignedUrlExpiredOrExpiring(url, now: _now())) {
      attemptedRefresh = true;
      final refreshed = await _refreshSignedUrl(url);
      if (refreshed != null && refreshed.isNotEmpty) {
        effectiveUrl = refreshed;
      }
    }

    final response = await _fetchWithAuthHeader(effectiveUrl, headers);
    if (!attemptedRefresh &&
        _refreshSignedUrl != null &&
        response.statusCode == 403) {
      unawaited(response.content.drain<void>().catchError((_) {}));
      final refreshed = await _refreshSignedUrl(url);
      if (refreshed != null &&
          refreshed.isNotEmpty &&
          refreshed != effectiveUrl) {
        return _fetchWithAuthHeader(refreshed, headers);
      }
    }

    return response;
  }
}
