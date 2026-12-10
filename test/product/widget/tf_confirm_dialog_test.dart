import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  testWidgets('onay true döner, vazgeç false döner', (tester) async {
    bool? result;
    await tester.pumpApp(
      Builder(
        builder: (context) => TfButton(
          label: 'Aç',
          onPressed: () async {
            result = await showTfConfirmDialog(
              context: context,
              title: 'Silinsin mi?',
              message: 'Kayıt siteden kaldırılacak.',
              confirmLabel: 'Sil',
              isDestructive: true,
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    expect(find.text('Vazgeç'), findsOneWidget);
    expect(find.byType(TfButton), findsNWidgets(3));
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  for (final size in TfTestSizes.all) {
    testWidgets('mobil ve masaüstü düzeninde taşma yok — ${size.width}', (
      tester,
    ) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => TfButton(
            label: 'Aç',
            onPressed: () => showTfConfirmDialog(
              context: context,
              title: 'Silinsin mi?',
              message: 'Kayıt siteden kaldırılacak.',
              confirmLabel: 'Sil',
              isDestructive: true,
            ),
          ),
        ),
        size: size,
      );
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Vazgeç'));
    });
  }
}
