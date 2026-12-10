import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  testWidgets('hata, kaydet ve vazgeç davranışlarını gösterir', (tester) async {
    var submitted = false;
    var cancelled = false;
    await tester.pumpApp(
      TfFormScaffold(
        errorMessage: 'Kaydedilemedi.',
        children: const [Text('Alan')],
        onSubmit: () => submitted = true,
        onCancel: () => cancelled = true,
      ),
    );

    expect(find.text('Kaydedilemedi.'), findsOneWidget);
    await tester.tap(find.text('Kaydet'));
    await tester.tap(find.text('Vazgeç'));
    expect(submitted, isTrue);
    expect(cancelled, isTrue);
  });

  testWidgets('gönderim sırasında kaydet yüklenir ve vazgeç kapanır', (
    tester,
  ) async {
    await tester.pumpApp(
      TfFormScaffold(
        onSubmit: () {},
        onCancel: () {},
        isSubmitting: true,
        children: const [Text('Alan')],
      ),
      settle: false,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<TfButton>(find.widgetWithText(TfButton, 'Vazgeç'))
          .onPressed,
      isNull,
    );
  });

  for (final size in TfTestSizes.all) {
    testWidgets('taşma yok — ${size.width}', (tester) async {
      await tester.pumpApp(
        TfFormScaffold(
          children: const [Text('Alan'), Text('Açıklama')],
          onSubmit: () {},
          onCancel: () {},
        ),
        size: size,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
