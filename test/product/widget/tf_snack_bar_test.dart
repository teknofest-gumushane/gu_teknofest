import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('mesaj ve hata ikonu gösterilir', (tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: Builder(
            builder: (scaffoldContext) => ElevatedButton(
              onPressed: () => showTfSnackBar(
                scaffoldContext,
                'İşlem tamamlanamadı.',
                isError: true,
              ),
              child: const Text('Göster'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Göster'));
    await tester.pump();
    expect(find.text('İşlem tamamlanamadı.'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    final colors = tester.element(find.byType(SnackBar)).tf.colors;
    final icon = tester.widget<TfIcon>(
      find.descendant(of: find.byType(SnackBar), matching: find.byType(TfIcon)),
    );
    expect(icon.icon, TfIcons.error);
    expect(icon.color, colors.danger);
  });

  testWidgets('isError false iken ikon çizilmez', (tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: Builder(
            builder: (scaffoldContext) => ElevatedButton(
              onPressed: () => showTfSnackBar(scaffoldContext, 'Kaydedildi.'),
              child: const Text('Göster'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Göster'));
    await tester.pump();
    expect(find.text('Kaydedildi.'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(SnackBar), matching: find.byType(TfIcon)),
      findsNothing,
    );
  });

  testWidgets('ScaffoldMessenger yoksa hata fırlatmaz', (tester) async {
    late BuildContext bareContext;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) {
            bareContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(() => showTfSnackBar(bareContext, 'Sessiz'), returnsNormally);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ikinci bildirim ilkini kapatır', (tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: Builder(
            builder: (scaffoldContext) => ElevatedButton(
              onPressed: () {
                showTfSnackBar(scaffoldContext, 'Birinci');
                showTfSnackBar(scaffoldContext, 'İkinci');
              },
              child: const Text('Göster'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Göster'));
    await tester.pump();
    expect(find.text('İkinci'), findsOneWidget);
    expect(find.text('Birinci'), findsNothing);
  });
}
