import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'applications klasöründe kişisel veri loglanmaz, kalıcı sağlayıcı ve bağlantı yoktur',
    () {
      final root = Directory('lib/features/admin/applications');
      expect(root.existsSync(), isTrue);

      final dartFiles = root
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (file) =>
                file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'),
          )
          .toList();
      expect(dartFiles, isNotEmpty);

      const personalFields = [
        'firstName',
        'lastName',
        'email',
        'phone',
        'about',
      ];
      final loggerCallPattern = RegExp(
        r'AppLogger\.[a-zA-Z]+\s*\([^;]*\)',
        dotAll: true,
      );

      for (final file in dartFiles) {
        final content = file.readAsStringSync();

        expect(
          content.contains('keepAlive'),
          isFalse,
          reason: '${file.path} içinde kalıcı sağlayıcı yasaktır (KVKK).',
        );
        expect(
          content.contains('mailto:') || content.contains('tel:'),
          isFalse,
          reason: '${file.path} içinde mailto:/tel: bağlantısı yasaktır.',
        );

        for (final match in loggerCallPattern.allMatches(content)) {
          final call = match.group(0)!;
          for (final field in personalFields) {
            expect(
              call.contains(field),
              isFalse,
              reason:
                  '${file.path} içinde AppLogger çağrısında $field geçiyor.',
            );
          }
        }
      }
    },
  );
}
