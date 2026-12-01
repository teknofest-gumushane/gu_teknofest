import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/core/constants/app_constants.dart';

/// `lib/l10n/app_tr.arb` ve `AppAssets` içerik korumaları (#21).
void main() {
  final arbFile = File('lib/l10n/app_tr.arb');
  final constantsFile = File('lib/core/constants/app_constants.dart');

  group('ARB ve içerik koruması', () {
    test('about ile başlayan hiçbir ARB değeri "Örnek" ile başlamaz', () {
      final raw =
          jsonDecode(arbFile.readAsStringSync()) as Map<String, Object?>;
      final aboutEntries = raw.entries.where(
        (entry) => entry.key.startsWith('about'),
      );

      expect(aboutEntries, isNotEmpty);
      for (final entry in aboutEntries) {
        final value = entry.value! as String;
        expect(value.trim(), isNotEmpty, reason: entry.key);
        expect(
          value.trimLeft().startsWith('Örnek'),
          isFalse,
          reason: '${entry.key} yer tutucu "Örnek" ile başlıyor: $value',
        );
      }
    });

    test('alt bilgi adresi ve bilgilendirme notu doludur', () {
      final raw =
          jsonDecode(arbFile.readAsStringSync()) as Map<String, Object?>;

      expect((raw['footerAddress']! as String).trim(), isNotEmpty);
      expect((raw['footerNote']! as String).trim(), isNotEmpty);
    });

    test('ARB ve AppConstants referans siteden içerik taşımaz', () {
      for (final file in [arbFile, constantsFile]) {
        final text = file.readAsStringSync().toLowerCase();
        expect(text, isNot(contains('maltepe')), reason: file.path);
        expect(text, isNot(contains('mauteknofest')), reason: file.path);
      }
    });

    test('tanımlı alt bilgi görselleri diskte mevcuttur', () {
      expect(
        File(AppAssets.universityLogo).existsSync(),
        isTrue,
        reason: AppAssets.universityLogo,
      );
      expect(
        File(AppAssets.campusImage).existsSync(),
        isTrue,
        reason: AppAssets.campusImage,
      );
    });
  });
}
