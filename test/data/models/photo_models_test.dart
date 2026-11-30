import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/paginated_photos_api_model.dart';
import 'package:keepyourphoto_app/data/models/photo_api_model.dart';

void main() {
  group('PhotoApiModel', () {
    test('deserializes Django PhotoSerializer payload with GeoJSON and URLs',
        () {
      const fullUrl =
          'https://d28l2i457gg9h0.cloudfront.net/images/user_4/photo.jpeg?Expires=1795&Signature=abc&Key-Pair-Id=K1';
      const thumbUrl =
          'https://d28l2i457gg9h0.cloudfront.net/images/user_4/thumb.jpeg?Expires=1795&Signature=def&Key-Pair-Id=K1';

      final model = PhotoApiModel.fromJson(<String, dynamic>{
        'pk': 101,
        'title': 'Posta de sol',
        'description': 'Costa Brava',
        'created_date': '2025-08-21T17:20:01Z',
        'geom': <String, dynamic>{
          'type': 'Point',
          'coordinates': <double>[3.1234, 41.9876],
        },
        'image': fullUrl,
        'thumbnail': thumbUrl,
        'user': 4,
        'album': 37,
      });

      final domain = model.toDomain(
        baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
      );

      expect(domain.id, 101);
      expect(domain.title, 'Posta de sol');
      expect(domain.description, 'Costa Brava');
      expect(domain.createdDate, DateTime.utc(2025, 8, 21, 17, 20, 1));
      expect(domain.longitude, 3.1234);
      expect(domain.latitude, 41.9876);
      expect(domain.imageUrl, fullUrl);
      expect(domain.thumbnailUrl, thumbUrl);
      expect(domain.gridImageUrl, thumbUrl);
      expect(domain.fullImageUrl, fullUrl);
      expect(domain.albumId, 37);
      expect(domain.userId, 4);
    });

    test('handles missing thumbnail, null geom, and relative URLs', () {
      final model = PhotoApiModel.fromJson(<String, dynamic>{
        'pk': 102,
        'image': '/media/photos/full.jpg',
        'thumbnail': null,
        'geom': null,
      });

      final domain = model.toDomain(
        baseUrl: 'https://www.keepyourphoto.com/apidjrframework/',
      );

      expect(
        domain.imageUrl,
        'https://www.keepyourphoto.com/media/photos/full.jpg',
      );
      expect(domain.gridImageUrl, domain.imageUrl);
      expect(domain.fullImageUrl, domain.imageUrl);
      expect(domain.latitude, isNull);
      expect(domain.longitude, isNull);
    });
  });

  group('PaginatedPhotosApiModel', () {
    test('deserializes DRF pagination envelope', () {
      final page = PaginatedPhotosApiModel.fromJson(<String, dynamic>{
        'count': 42,
        'next': 'https://www.keepyourphoto.com/apidjrframework/photos/?page=2',
        'previous': null,
        'results': <Map<String, dynamic>>[
          <String, dynamic>{'pk': 1, 'title': 'A'},
          <String, dynamic>{'pk': 2, 'title': 'B'},
        ],
      });

      expect(page.count, 42);
      expect(page.next, endsWith('page=2'));
      expect(page.previous, isNull);
      expect(page.results.map((e) => e.pk), <int>[1, 2]);
    });
  });
}
