import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../helpers/repo_sources.dart';

/// `firebase/firestore.rules` içindeki sınır sayılarının [Limits] sabitleriyle
/// birebir eşit olduğunu doğrular (D-35, D-38, D-41, #66).
///
/// Kural dili liste öğelerinin tek tek uzunluğunu döngüyle denetleyemediği için
/// `Limits.tagMaxLength` kurallarda yer almaz ve bu kümenin dışındadır.
///
/// `firebase/storage.rules` içindeki görsel boyut sınırını ve dosya adı desenini
/// [Limits.imageMaxBytes] ve [StoragePaths.fileNamePattern] ile eşitler (D-46,
/// #100). Değer `let v = …;` ya da `return …;` biçiminde yazılabilir.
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

  test('storage.rules içindeki Limits ve StoragePaths değerleri Dart ile aynı', () {
    const expectedStorageLimits = <String, int>{
      'imageMaxBytes': Limits.imageMaxBytes,
    };
    final source = readRepoFile('firebase/storage.rules');
    final limitBindingPattern = RegExp(
      r'^[ \t]*(?!//).*(?:=|return)[ \t]*(\d+)[ \t]*;[ \t]*//[ \t]*'
      r'Limits\.([A-Za-z0-9_]+)',
      multiLine: true,
    );
    // Yalnız kod satırlarındaki işaretler sayılır; başlık yorumu adları anar.
    final limitCommentPattern = RegExp(
      r'^[ \t]*(?!//).*//\s*Limits\.([A-Za-z0-9_]+)',
      multiLine: true,
    );
    final patternBinding = RegExp(
      r"^[ \t]*(?!//).*(?:=|return)[ \t]*'([^']*)'[ \t]*;[ \t]*//[ \t]*"
      r'StoragePaths\.fileNamePattern[ \t]*$',
      multiLine: true,
    );
    final patternComment = RegExp(
      r'^[ \t]*(?!//).*//\s*StoragePaths\.fileNamePattern',
      multiLine: true,
    );

    final limitAnnotations = limitCommentPattern.allMatches(source).toList();
    final limitBindings = [
      for (final m in limitBindingPattern.allMatches(source))
        (name: m.group(2)!, value: int.parse(m.group(1)!)),
    ];
    expect(
      limitBindings.length,
      limitAnnotations.length,
      reason:
          'Her `// Limits.<ad>` yorumu `= <sayı>; // Limits.<ad>` ya da '
          '`return <sayı>; // Limits.<ad>` biçiminde olmalıdır.',
    );
    for (final entry in limitBindings) {
      expect(
        expectedStorageLimits.containsKey(entry.name),
        isTrue,
        reason: 'Bilinmeyen ya da kapsam dışı sınır: Limits.${entry.name}',
      );
      expect(
        entry.value,
        expectedStorageLimits[entry.name],
        reason:
            'storage.rules içindeki Limits.${entry.name} (${entry.value}) '
            'Dart sabitiyle (${expectedStorageLimits[entry.name]}) uyuşmuyor.',
      );
    }
    expect(
      {for (final entry in limitBindings) entry.name},
      expectedStorageLimits.keys.toSet(),
      reason: 'Limits.imageMaxBytes storage.rules içinde geçmeli.',
    );

    final patternBindings = patternBinding.allMatches(source).toList();
    expect(
      patternBindings.length,
      patternComment.allMatches(source).length,
      reason:
          "Her `// StoragePaths.fileNamePattern` yorumu `= '<desen>'; // …` "
          "ya da `return '<desen>'; // …` biçiminde olmalıdır.",
    );
    expect(
      patternBindings,
      hasLength(1),
      reason: 'storage.rules içinde tek bir dosya adı deseni bulunmalı.',
    );
    final rulesPattern = patternBindings.single
        .group(1)!
        .replaceAll(
          r'\\',
          r'\',
        );
    expect(
      rulesPattern,
      '^${StoragePaths.fileNamePattern}\$',
      reason:
          'storage.rules içindeki dosya adı deseni StoragePaths.fileNamePattern '
          'ile uyuşmuyor.',
    );
  });
}
