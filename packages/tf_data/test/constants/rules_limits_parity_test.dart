import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../helpers/repo_sources.dart';

/// `firebase/firestore.rules` içindeki sınır sayılarının [Limits] sabitleriyle
/// birebir eşit olduğunu doğrular (D-35, D-38, D-41, #66).
///
/// Kural dili liste öğelerinin tek tek uzunluğunu döngüyle denetleyemediği için
/// `Limits.tagMaxLength` kurallarda yer almaz ve bu kümenin dışındadır.
void main() {
  const expectedLimits = <String, int>{
    'nameMinLength': Limits.nameMinLength,
    'nameMaxLength': Limits.nameMaxLength,
    'classYearMaxLength': Limits.classYearMaxLength,
    'departmentMinLength': Limits.departmentMinLength,
    'departmentMaxLength': Limits.departmentMaxLength,
    'emailMaxLength': Limits.emailMaxLength,
    'aboutMaxLength': Limits.aboutMaxLength,
    'kvkkVersionMaxLength': Limits.kvkkVersionMaxLength,
    'shortTextMaxLength': Limits.shortTextMaxLength,
    'longTextMaxLength': Limits.longTextMaxLength,
    'tagsMaxCount': Limits.tagsMaxCount,
    'displayOrderMax': Limits.displayOrderMax,
    'statMaxValue': Limits.statMaxValue,
  };

  test('firestore.rules içindeki tüm Limits.<ad> sınırları Limits ile aynı', () {
    final source = readRepoFile('firebase/firestore.rules');
    final bindingPattern = RegExp(
      r'^[ \t]*(?!//).*=[ \t]*(\d+)[ \t]*;[ \t]*//[ \t]*Limits\.([A-Za-z0-9_]+)',
      multiLine: true,
    );
    final commentPattern = RegExp(r'//\s*Limits\.([A-Za-z0-9_]+)');

    final allAnnotations = [
      for (final m in commentPattern.allMatches(source)) m.group(1)!,
    ];
    final bindings = [
      for (final m in bindingPattern.allMatches(source))
        (name: m.group(2)!, value: int.parse(m.group(1)!)),
    ];

    expect(
      bindings.length,
      allAnnotations.length,
      reason:
          'Her `// Limits.<ad>` yorumu `= <sayı>; // Limits.<ad>` biçiminde '
          'olmalıdır.',
    );

    final seenNames = <String>{};
    for (final entry in bindings) {
      expect(
        expectedLimits.containsKey(entry.name),
        isTrue,
        reason: 'Bilinmeyen ya da kapsam dışı sınır: Limits.${entry.name}',
      );
      expect(
        entry.value,
        expectedLimits[entry.name],
        reason:
            'firestore.rules içindeki Limits.${entry.name} (${entry.value}) '
            'Dart sabitiyle (${expectedLimits[entry.name]}) uyuşmuyor.',
      );
      seenNames.add(entry.name);
    }

    expect(
      seenNames,
      expectedLimits.keys.toSet(),
      reason:
          'Beklenen 13 Limits sabitinin tamamı firestore.rules içinde geçmeli.',
    );
  });
}
