import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/services/authenticated_cache_manager.dart';
import 'package:keepyourphoto_app/data/services/temp_file_cleaner.dart';

void main() {
  group('stableImageCacheKey', () {
    test('leaves URLs without signature parameters unchanged', () {
      const plainUrl = 'https://d28l2i457gg9h0.cloudfront.net/photos/123.jpg';
      const sizedUrl =
          'https://www.keepyourphoto.com/media/photos/123.jpg?size=thumb';

      expect(stableImageCacheKey(plainUrl), plainUrl);
      expect(stableImageCacheKey(sizedUrl), sizedUrl);
    });

    test('strips CloudFront and S3 signature parameters while keeping non-signature params',
        () {
      const signedA =
          'https://d28l2i457gg9h0.cloudfront.net/photos/123.jpg?size=thumb&Expires=1700000000&Signature=abc123&Key-Pair-Id=APKAI';
      const signedB =
          'https://d28l2i457gg9h0.cloudfront.net/photos/123.jpg?size=thumb&Expires=1700009999&Signature=xyz999&Key-Pair-Id=APKAI';

      expect(
        stableImageCacheKey(signedA),
        'https://d28l2i457gg9h0.cloudfront.net/photos/123.jpg?size=thumb',
      );
      expect(stableImageCacheKey(signedA), stableImageCacheKey(signedB));

      const s3OnlySigned =
          'https://bucket.s3.amazonaws.com/img.jpg?X-Amz-Algorithm=AWS4&X-Amz-Signature=deadbeef';
      expect(
        stableImageCacheKey(s3OnlySigned),
        'https://bucket.s3.amazonaws.com/img.jpg',
      );
    });
  });

  group('AuthenticatedCacheManager defaults', () {
    test('uses bounded object count and short stale period', () {
      expect(AuthenticatedCacheManager.defaultMaxCacheObjects, 100);
      expect(
        AuthenticatedCacheManager.defaultStalePeriod,
        const Duration(days: 2),
      );
    });
  });

  group('deleteTempPickedFileIfCached', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('kyp_cache_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('deletes image_picker temporary copies inside system temp', () async {
      final pickerFile = File('${tempDir.path}/image_picker_42.jpg');
      await pickerFile.writeAsBytes(<int>[1, 2, 3]);
      final scaledPickerFile =
          File('${tempDir.path}/scaled_image_picker_99.jpg');
      await scaledPickerFile.writeAsBytes(<int>[4, 5, 6]);

      await deleteTempPickedFileIfCached(pickerFile.path);
      await deleteTempPickedFileIfCached(scaledPickerFile.path);

      expect(await pickerFile.exists(), isFalse);
      expect(await scaledPickerFile.exists(), isFalse);
    });

    test('preserves non-picker files', () async {
      final userFile = File('${tempDir.path}/vacation.jpg');
      await userFile.writeAsBytes(<int>[1, 2, 3]);

      await deleteTempPickedFileIfCached(userFile.path);

      expect(await userFile.exists(), isTrue);
    });
  });
}
