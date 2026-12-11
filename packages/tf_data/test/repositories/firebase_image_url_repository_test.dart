import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_storage_service.dart';

const _path = 'gallery/g01/20261001T100001Z_0000000000000001.jpg';
const _url = 'https://depo.ornek.test/g01.jpg';

void main() {
  late FakeStorageService storage;
  late FirebaseImageUrlRepository repository;

  setUp(() {
    storage = FakeStorageService();
    repository = FirebaseImageUrlRepository(storage);
  });

  test('boş ve boşluklu yol servise gitmeden null döner', () async {
    final empty = await repository.resolveUrl('');
    final blank = await repository.resolveUrl('   ');

    expect(empty, isA<FirebaseSuccess<String?, StorageError>>());
    expect(empty.dataOrNull, isNull);
    expect(blank, isA<FirebaseSuccess<String?, StorageError>>());
    expect(blank.dataOrNull, isNull);
    expect(storage.downloadUrlCalls, isEmpty);
  });

  test('başarıda adresi döner; ikinci çağrı servise gitmez', () async {
    storage.downloadUrlResults[_path] = const FirebaseSuccess(_url);

    final first = await repository.resolveUrl(_path);
    final second = await repository.resolveUrl(_path);

    expect(first.dataOrNull, _url);
    expect(second.dataOrNull, _url);
    expect(storage.downloadUrlCalls, [_path]);
  });

  test('notFound başarı + null döner ve belleğe alınmaz', () async {
    storage.downloadUrlResults[_path] = const FirebaseFailure(
      StorageError.notFound,
    );

    final first = await repository.resolveUrl(_path);
    final second = await repository.resolveUrl(_path);

    expect(first, isA<FirebaseSuccess<String?, StorageError>>());
    expect(first.dataOrNull, isNull);
    expect(second.dataOrNull, isNull);
    expect(storage.downloadUrlCalls, [_path, _path]);
  });

  test('unauthorized aynı hatayla döner', () async {
    storage.downloadUrlResults[_path] = const FirebaseFailure(
      StorageError.unauthorized,
      message: 'kural reddi',
    );

    final result = await repository.resolveUrl(_path);

    expect(result, isA<FirebaseFailure<String?, StorageError>>());
    expect(result.errorOrNull, StorageError.unauthorized);
    expect((result as FirebaseFailure).message, 'kural reddi');
  });
}
