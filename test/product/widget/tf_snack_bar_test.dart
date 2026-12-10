import 'package:flutter_test/flutter_test.dart';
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
