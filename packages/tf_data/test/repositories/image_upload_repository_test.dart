import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_app_clock.dart';
import '../fakes/fake_storage_service.dart';

const List<int> _pngSignature = [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
];

/// [length] baytlık PNG imzalı dizi.
Uint8List _png([int length = 16]) =>
    Uint8List(length)..setRange(0, _pngSignature.length, _pngSignature);

Uint8List _jpeg() => Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0]);

Uint8List _webp() => Uint8List.fromList([
  ...'RIFF'.codeUnits,
  1,
  2,
  3,
  4,
  ...'WEBPVP8 '.codeUnits,
]);

Uint8List _gif() => Uint8List.fromList('GIF89a'.codeUnits);

void main() {
  group('ImageUploadPolicy.check', () {
    test('boş → noFile', () {
      expect(
        ImageUploadPolicy.check(Uint8List(0)).errorOrNull,
        StorageError.noFile,
      );
    });

    test('GIF → invalidType', () {
      expect(
        ImageUploadPolicy.check(_gif()).errorOrNull,
        StorageError.invalidType,
      );
    });

    test('imageMaxBytes uzunlukta PNG → sizeLimit', () {
      expect(
        ImageUploadPolicy.check(_png(Limits.imageMaxBytes)).errorOrNull,
        StorageError.sizeLimit,
      );
    });

    test('bir bayt eksiği başarılı ve içerik türünü döner', () {
      final result = ImageUploadPolicy.check(_png(Limits.imageMaxBytes - 1));

      expect(result, isA<FirebaseSuccess<String, StorageError>>());
      expect(result.dataOrNull, 'image/png');
    });
  });

  group('FirebaseImageUploadRepository', () {
    late FakeStorageService storage;
    late FirebaseImageUploadRepository repository;

    setUp(() {
      storage = FakeStorageService();
      repository = FirebaseImageUploadRepository(
        storage,
        clock: FakeAppClock(DateTime.utc(2026, 12, 11, 9, 30, 5)),
        random: Random(1),
      );
    });

    test('yol kaydın klasöründe, uzantı ve tür baytlarla uyumlu', () async {
      const owner = ImageOwner.gallery('g01');

      final png = await repository.uploadImage(owner: owner, bytes: _png());
      final jpeg = await repository.uploadImage(owner: owner, bytes: _jpeg());
      final webp = await repository.uploadImage(owner: owner, bytes: _webp());

      for (final result in [png, jpeg, webp]) {
        expect(result, isA<FirebaseSuccess<String, StorageError>>());
        expect(owner.owns(result.dataOrNull!), isTrue);
        expect(result.dataOrNull, startsWith('gallery/g01/20261211T093005Z_'));
      }
      expect(png.dataOrNull, endsWith('.png'));
      expect(jpeg.dataOrNull, endsWith('.jpg'));
      expect(webp.dataOrNull, endsWith('.webp'));
      expect(storage.uploads.map((call) => call.contentType), [
        'image/png',
        'image/jpeg',
        'image/webp',
      ]);
      expect(storage.uploads.map((call) => call.path), [
        png.dataOrNull,
        jpeg.dataOrNull,
        webp.dataOrNull,
      ]);
      expect(storage.uploads.first.bytes, _png());
    });

    test('ilerleme servisten çağırana iletilir', () async {
      storage.progressSteps = [0, 0.5, 1];
      final steps = <double>[];

      await repository.uploadImage(
        owner: const ImageOwner.project('p1'),
        bytes: _png(),
        onProgress: steps.add,
      );

      expect(steps, [0, 0.5, 1]);
    });

    test('servis hatası aynen döner', () async {
      storage.uploadResult = const FirebaseFailure(StorageError.unauthorized);

      final result = await repository.uploadImage(
        owner: const ImageOwner.member('m1'),
        bytes: _png(),
      );

      expect(result.errorOrNull, StorageError.unauthorized);
    });

    test('denetimden geçmeyen bayt servise gitmez', () async {
      final result = await repository.uploadImage(
        owner: const ImageOwner.event('e1'),
        bytes: _gif(),
      );

      expect(result.errorOrNull, StorageError.invalidType);
      expect(storage.uploads, isEmpty);
    });

    test('geçersiz kimlik unknown döner, fırlatmaz', () async {
      final result = await repository.uploadImage(
        owner: const ImageOwner.project('a/b'),
        bytes: _png(),
      );

      expect(result.errorOrNull, StorageError.unknown);
      expect(storage.uploads, isEmpty);
    });
  });

  group('MockImageUploadRepository', () {
    late MockImageUploadRepository repository;

    setUp(() {
      repository = MockImageUploadRepository(
        clock: FakeAppClock(DateTime.utc(2026, 12, 11, 9, 30, 5)),
        random: Random(1),
      );
    });

    test('aynı denetimi yapar; reddedilen yol kaydedilmez', () async {
      const owner = ImageOwner.gallery('g01');

      final empty = await repository.uploadImage(
        owner: owner,
        bytes: Uint8List(0),
      );
      final gif = await repository.uploadImage(owner: owner, bytes: _gif());
      final large = await repository.uploadImage(
        owner: owner,
        bytes: _png(Limits.imageMaxBytes),
      );
      final badId = await repository.uploadImage(
        owner: const ImageOwner.event(''),
        bytes: _png(),
      );

      expect(empty.errorOrNull, StorageError.noFile);
      expect(gif.errorOrNull, StorageError.invalidType);
      expect(large.errorOrNull, StorageError.sizeLimit);
      expect(badId.errorOrNull, StorageError.unknown);
      expect(repository.uploadedPaths, isEmpty);
    });

    test('ağsız geçerli yol döner; onProgress 0 ve 1', () async {
      const owner = ImageOwner.clubLogo();
      final steps = <double>[];

      final first = await repository.uploadImage(
        owner: owner,
        bytes: _jpeg(),
        onProgress: steps.add,
      );
      final second = await repository.uploadImage(owner: owner, bytes: _png());

      expect(steps, [0, 1]);
      expect(owner.owns(first.dataOrNull!), isTrue);
      expect(first.dataOrNull, endsWith('.jpg'));
      expect(owner.owns(second.dataOrNull!), isTrue);
      expect(first.dataOrNull, isNot(second.dataOrNull));
      expect(repository.uploadedPaths, [first.dataOrNull, second.dataOrNull]);
    });
  });
}
