import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

/// Pencereyi açan düğmeyi çizer, açar ve sonucu [_DialogResult]'a yazar.
Future<_DialogResult> _openDialog(
  WidgetTester tester, {
  Size size = TfTestSizes.desktop,
  bool isDestructive = true,
}) async {
  final holder = _DialogResult();
  await tester.pumpApp(
    Builder(
      builder: (context) => TfButton(
        label: 'Aç',
        onPressed: () async {
          holder
            ..value = await showTfConfirmDialog(
              context: context,
              title: 'Silinsin mi?',
              message: 'Kayıt siteden kaldırılacak.',
              confirmLabel: 'Sil',
              isDestructive: isDestructive,
            )
            ..completed = true;
        },
      ),
    ),
    size: size,
  );
  await tester.tap(find.text('Aç'));
  await tester.pumpAndSettle();
  return holder;
}

final class _DialogResult {
  bool? value;
  bool completed = false;
}

void main() {
  testWidgets('onay düğmesi true döner', (tester) async {
    final result = await _openDialog(tester);
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(result.completed, isTrue);
    expect(result.value, isTrue);
  });

  testWidgets('Vazgeç false döner', (tester) async {
    final result = await _openDialog(tester);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(result.value, isFalse);
  });

  testWidgets('Esc false döner', (tester) async {
    final result = await _openDialog(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Silinsin mi?'), findsNothing);
    expect(result.value, isFalse);
  });

  testWidgets('dışarı tıklama false döner', (tester) async {
    final result = await _openDialog(tester);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.text('Silinsin mi?'), findsNothing);
    expect(result.value, isFalse);
  });

  testWidgets('açılışta odak Vazgeç düğmesindedir', (tester) async {
    await _openDialog(tester);
    final focusedContext = FocusManager.instance.primaryFocus?.context;
    expect(focusedContext, isNotNull);
    expect(
      focusedContext!.findAncestorWidgetOfExactType<TfButton>()?.label,
      'Vazgeç',
    );
  });

  for (final (key, name) in [
    (LogicalKeyboardKey.enter, 'Enter'),
    (LogicalKeyboardKey.space, 'Space'),
  ]) {
    testWidgets('açılışta $name Vazgeç gibi çalışır, false döner', (
      tester,
    ) async {
      final result = await _openDialog(tester);
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(find.text('Silinsin mi?'), findsNothing);
      expect(result.completed, isTrue);
      expect(result.value, isFalse);
    });
  }

  testWidgets('isDestructive danger, değilse primary görünüm verir', (
    tester,
  ) async {
    await _openDialog(tester);
    expect(
      tester.widget<TfButton>(find.widgetWithText(TfButton, 'Sil')).variant,
      TfButtonVariant.danger,
    );
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    await _openDialog(tester, isDestructive: false);
    expect(
      tester.widget<TfButton>(find.widgetWithText(TfButton, 'Sil')).variant,
      TfButtonVariant.primary,
    );
  });

  testWidgets('geniş ekranda düğmeler yan yana, önce Vazgeç', (tester) async {
    await _openDialog(tester);
    final cancel = tester.getRect(find.widgetWithText(TfButton, 'Vazgeç'));
    final confirm = tester.getRect(find.widgetWithText(TfButton, 'Sil'));
    expect(cancel.center.dy, moreOrLessEquals(confirm.center.dy));
    expect(cancel.right, lessThan(confirm.left));
  });

  testWidgets("320 px'te düğmeler alt alta ve tam genişlikte", (tester) async {
    await _openDialog(tester, size: TfTestSizes.mobile);
    final cancel = tester.getRect(find.widgetWithText(TfButton, 'Vazgeç'));
    final confirm = tester.getRect(find.widgetWithText(TfButton, 'Sil'));
    expect(cancel.bottom, lessThanOrEqualTo(confirm.top));
    expect(cancel.width, moreOrLessEquals(confirm.width));
    expect(cancel.left, moreOrLessEquals(confirm.left));
  });

  for (final size in TfTestSizes.all) {
    testWidgets('taşma yok — ${size.width}', (tester) async {
      await _openDialog(tester, size: size);
      expect(tester.takeException(), isNull);
    });
  }
}
