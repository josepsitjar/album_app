import 'dart:io';

/// Deletes a temporary file created by `image_picker` in a cache/temp
/// directory once it is no longer needed, leaving user-owned files untouched.
Future<void> deleteTempPickedFileIfCached(String path) async {
  if (path.isEmpty) return;

  final normalized = path.replaceAll('\\', '/');
  final fileName = normalized.split('/').last;
  final isPickerCopy = fileName.startsWith('image_picker') ||
      fileName.startsWith('scaled_image_picker');
  final tempPrefix = Directory.systemTemp.path.replaceAll('\\', '/');
  final inCacheOrTemp =
      normalized.contains('/cache/') || normalized.startsWith(tempPrefix);

  if (!isPickerCopy || !inCacheOrTemp) {
    return;
  }

  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {
    // Best-effort cleanup; ignore OS/permission errors.
  }
}
