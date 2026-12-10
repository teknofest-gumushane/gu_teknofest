import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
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

  testWidgets('hata kutusu liveRegion olarak duyurulur', (tester) async {
    await tester.pumpApp(
      TfFormScaffold(
        errorMessage: 'Kaydedilemedi.',
        children: const [Text('Alan')],
        onSubmit: () {},
        onCancel: () {},
      ),
    );
    expect(
      find.ancestor(
        of: find.text('Kaydedilemedi.'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.liveRegion ?? false),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('hata yokken hata kutusu çizilmez', (tester) async {
    await tester.pumpApp(
      TfFormScaffold(
        errorMessage: '',
        children: const [Text('Alan')],
        onSubmit: () {},
        onCancel: () {},
      ),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && (widget.properties.liveRegion ?? false),
      ),
      findsNothing,
    );
  });

  testWidgets("1440 px'te içerik formMaxWidth'i aşmaz", (tester) async {
    await tester.pumpApp(
      TfFormScaffold(
        children: const [Text('Alan')],
        onSubmit: () {},
        onCancel: () {},
      ),
      size: TfTestSizes.wide,
    );
    final save = tester.getRect(find.widgetWithText(TfButton, 'Kaydet'));
    final field = tester.getRect(find.text('Alan'));
    expect(save.right - field.left, lessThanOrEqualTo(TfSizes.formMaxWidth));
  });

  testWidgets('geniş ekranda önce Vazgeç, sonra Kaydet yan yana', (
    tester,
  ) async {
    await tester.pumpApp(
      TfFormScaffold(
        children: const [Text('Alan')],
        onSubmit: () {},
        onCancel: () {},
      ),
    );
    final cancel = tester.getRect(find.widgetWithText(TfButton, 'Vazgeç'));
    final save = tester.getRect(find.widgetWithText(TfButton, 'Kaydet'));
    expect(cancel.center.dy, moreOrLessEquals(save.center.dy));
    expect(cancel.right, lessThan(save.left));
  });

  testWidgets("320 px'te önce Kaydet, düğmeler alt alta ve tam genişlik", (
    tester,
  ) async {
    await tester.pumpApp(
      TfFormScaffold(
        children: const [Text('Alan')],
        onSubmit: () {},
        onCancel: () {},
      ),
      size: TfTestSizes.mobile,
    );
    final cancel = tester.getRect(find.widgetWithText(TfButton, 'Vazgeç'));
    final save = tester.getRect(find.widgetWithText(TfButton, 'Kaydet'));
    expect(save.bottom, lessThanOrEqualTo(cancel.top));
    expect(save.width, moreOrLessEquals(cancel.width));
  });

  testWidgets('submitLabel verilirse Kaydet yerine o yazılır', (tester) async {
    await tester.pumpApp(
      TfFormScaffold(
        submitLabel: 'Yayımla',
        children: const [Text('Alan')],
        onSubmit: () {},
        onCancel: () {},
      ),
    );
    expect(find.text('Yayımla'), findsOneWidget);
    expect(find.text('Kaydet'), findsNothing);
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
