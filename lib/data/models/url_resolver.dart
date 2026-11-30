/// Resolves a potentially relative API media URL against [baseUrl].
String? resolveApiUrl(String? rawUrl, {required String baseUrl}) {
  final trimmed = rawUrl?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  final parsed = Uri.tryParse(trimmed);
  if (parsed != null && parsed.hasScheme) {
    return trimmed;
  }
  return Uri.parse(baseUrl).resolve(trimmed).toString();
}
