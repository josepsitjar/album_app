import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/album_api_model.dart';

void main() {
  group('AlbumApiModel', () {
    test('deserializes Django AlbumSerializer payload with CloudFront URL', () {
      const signedUrl =
          'https://d28l2i457gg9h0.cloudfront.net/images/user_4/cover.jpeg?Expires=1795896925&Signature=abc&Key-Pair-Id=K1Z2';

      final model = AlbumApiModel.fromJson(<String, dynamic>{
        'pk': 37,
        'title': 'Estiu 2025',
        'description': 'Vacances a la costa',
        'user': 4,
        'photos': <int>[10, 11, 12],
        'image': signedUrl,
      });

      final domain = model.toDomain(
        baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
      );

      expect(domain.id, 37);
      expect(domain.title, 'Estiu 2025');
      expect(domain.description, 'Vacances a la costa');
      expect(domain.userId, 4);
      expect(domain.photoIds, <int>[10, 11, 12]);
      expect(domain.imageUrl, signedUrl);
    });

    test('handles null image/description and resolves relative image paths',
        () {
      final withoutImage = AlbumApiModel.fromJson(<String, dynamic>{
        'pk': 1,
        'title': 'Sense portada',
        'description': null,
        'image': null,
      }).toDomain(
        baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
      );

      expect(withoutImage.imageUrl, isNull);
      expect(withoutImage.description, isNull);
      expect(withoutImage.photoIds, isEmpty);

      final relativeImage = AlbumApiModel.fromJson(<String, dynamic>{
        'pk': 2,
        'title': 'Relativa',
        'image': '/media/album/cover.jpg',
      }).toDomain(
        baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
      );

      expect(
        relativeImage.imageUrl,
        'https://www.keepyourphoto.com/media/album/cover.jpg',
      );
    });
  });
}
