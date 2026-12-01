import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  group('MockImageUrlRepository', () {
    const repository = MockImageUrlRepository();

    test('dolu yol için başarıyla null döner', () async {
      final result = await repository.resolveUrl(
        'gallery/g01/20261001T100001Z_0000000000000001.jpg',
      );

      expect(result, isA<FirebaseSuccess<String?, StorageError>>());
      expect(result.dataOrNull, isNull);
    });

    test('boş yol için başarıyla null döner', () async {
      final result = await repository.resolveUrl('');

      expect(result, isA<FirebaseSuccess<String?, StorageError>>());
      expect(result.dataOrNull, isNull);
    });
  });
}
