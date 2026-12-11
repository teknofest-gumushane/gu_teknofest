import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

Uint8List _bytes(List<int> values) => Uint8List.fromList(values);

void main() {
  group('ImageContentType.detect', () {
    test('JPEG imzası image/jpeg', () {
      expect(
        ImageContentType.detect(_bytes([0xFF, 0xD8, 0xFF, 0xE0, 0x00])),
        'image/jpeg',
      );
    });

    test('PNG imzası image/png', () {
      expect(
        ImageContentType.detect(
          _bytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00]),
        ),
        'image/png',
      );
    });

    test('RIFF + 4 bayt + WEBP imzası image/webp', () {
      expect(
        ImageContentType.detect(
          _bytes([...'RIFF'.codeUnits, 1, 2, 3, 4, ...'WEBPVP8 '.codeUnits]),
        ),
        'image/webp',
      );
    });

    test('GIF89a tanınmaz', () {
      expect(ImageContentType.detect(_bytes('GIF89a'.codeUnits)), isNull);
    });

    test('boş dizi tanınmaz', () {
      expect(ImageContentType.detect(Uint8List(0)), isNull);
    });

    test('3 baytlık kısa dizi tanınmaz', () {
      expect(ImageContentType.detect(_bytes([0x89, 0x50, 0x4E])), isNull);
    });

    test('RIFF + WAVE tanınmaz', () {
      expect(
        ImageContentType.detect(
          _bytes([...'RIFF'.codeUnits, 1, 2, 3, 4, ...'WAVEfmt '.codeUnits]),
        ),
        isNull,
      );
    });
  });
}
