const Set<String> _transientSignatureParams = <String>{
  'awsaccesskeyid',
  'expires',
  'key-pair-id',
  'policy',
  'signature',
  'x-amz-algorithm',
  'x-amz-credential',
  'x-amz-date',
  'x-amz-expires',
  'x-amz-security-token',
  'x-amz-signature',
  'x-amz-signedheaders',
};

/// Returns a deterministic cache key for [url], stripping transient S3 or
/// CloudFront signature query parameters so refreshed signed URLs do not
/// accumulate duplicate cached files on disk.
String stableImageCacheKey(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.queryParametersAll.isEmpty) {
    return url;
  }

  final filtered = <String, List<String>>{};
  var removedAny = false;
  for (final entry in uri.queryParametersAll.entries) {
    if (_transientSignatureParams.contains(entry.key.toLowerCase())) {
      removedAny = true;
    } else {
      filtered[entry.key] = entry.value;
    }
  }

  if (!removedAny) {
    return url;
  }

  if (filtered.isEmpty) {
    return uri
        .replace(queryParameters: <String, String>{})
        .toString()
        .replaceFirst(RegExp(r'\?$'), '');
  }

  return uri.replace(queryParameters: filtered).toString();
}

/// Extracts the UTC expiration timestamp from a CloudFront (`Expires`) or
/// S3 v4 (`X-Amz-Date` + `X-Amz-Expires`) signed URL, or `null` if unsigned.
DateTime? extractSignedUrlExpiration(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.queryParameters.isEmpty) {
    return null;
  }

  String? paramIgnoreCase(String target) {
    final lower = target.toLowerCase();
    for (final entry in uri.queryParameters.entries) {
      if (entry.key.toLowerCase() == lower) {
        return entry.value;
      }
    }
    return null;
  }

  final cloudFrontExpires = paramIgnoreCase('Expires');
  if (cloudFrontExpires != null) {
    final epochSeconds = int.tryParse(cloudFrontExpires);
    if (epochSeconds != null) {
      return DateTime.fromMillisecondsSinceEpoch(
        epochSeconds * 1000,
        isUtc: true,
      );
    }
  }

  final amzDate = paramIgnoreCase('X-Amz-Date');
  final amzExpires = paramIgnoreCase('X-Amz-Expires');
  if (amzDate != null && amzExpires != null) {
    final parsedDate = _parseAmzDate(amzDate);
    final ttlSeconds = int.tryParse(amzExpires);
    if (parsedDate != null && ttlSeconds != null) {
      return parsedDate.add(Duration(seconds: ttlSeconds));
    }
  }

  return null;
}

/// Returns `true` when [url] is a signed URL whose expiration is already past
/// or within [buffer] of expiring. Unsigned URLs always return `false`.
bool isSignedUrlExpiredOrExpiring(
  String url, {
  Duration buffer = const Duration(seconds: 60),
  DateTime? now,
}) {
  final expiresAt = extractSignedUrlExpiration(url);
  if (expiresAt == null) {
    return false;
  }
  final currentUtc = (now ?? DateTime.now()).toUtc();
  return !currentUtc.add(buffer).isBefore(expiresAt);
}

DateTime? _parseAmzDate(String raw) {
  // Expected compact ISO-8601 UTC format: YYYYMMDDTHHMMSSZ
  final match = RegExp(r'^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})(\d{2})Z$')
      .firstMatch(raw);
  if (match == null) {
    return null;
  }
  return DateTime.utc(
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3)!),
    int.parse(match.group(4)!),
    int.parse(match.group(5)!),
    int.parse(match.group(6)!),
  );
}
