import 'package:flutter_test/flutter_test.dart';
import 'package:keepyourphoto_app/data/models/token_response_api_model.dart';
import 'package:keepyourphoto_app/data/models/user_info_api_model.dart';

void main() {
  group('TokenResponseApiModel', () {
    test('deserializes DRF auth token', () {
      final model = TokenResponseApiModel.fromJson(<String, dynamic>{
        'token': 'drf-token-123',
      });

      expect(model.token, 'drf-token-123');
    });
  });

  group('UserInfoApiModel', () {
    test('deserializes snake_case fields from Django UserSerializer', () {
      final model = UserInfoApiModel.fromJson(<String, dynamic>{
        'email': 'josep@keepyourphoto.com',
        'birth_date': '1990-05-12',
        'paid': true,
        'contracted_size': 50,
      });

      expect(model.email, 'josep@keepyourphoto.com');
      expect(model.birthDate, '1990-05-12');
      expect(model.paid, isTrue);
      expect(model.contractedSize, 50);

      final domain = model.toDomain();
      expect(domain.email, 'josep@keepyourphoto.com');
      expect(domain.displayName, 'josep@keepyourphoto.com');
      expect(domain.birthDate, '1990-05-12');
      expect(domain.paid, isTrue);
      expect(domain.contractedSize, 50.0);
    });

    test('handles missing email and nullable birth_date and contracted_size',
        () {
      final model = UserInfoApiModel.fromJson(<String, dynamic>{
        'birth_date': null,
        'paid': false,
        'contracted_size': null,
      });

      final domain = model.toDomain(fallbackName: 'josep@keepyourphoto.com');
      expect(domain.email, isNull);
      expect(domain.displayName, 'josep@keepyourphoto.com');
      expect(domain.birthDate, isNull);
      expect(domain.paid, isFalse);
      expect(domain.contractedSize, isNull);
    });
  });
}
