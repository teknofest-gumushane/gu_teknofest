import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  testWidgets('başlık, alt başlık, rozet ve eylemler görünür', (tester) async {
    await tester.pumpApp(
      TfListRow(
        title: 'Örnek etkinlik',
        subtitle: '12 Aralık 2026',
        badges: const [Text('Yaklaşan')],
        actions: [
          TfIconButton(icon: TfIcons.edit, label: 'Düzenle', onPressed: () {}),
        ],
      ),
    );

    expect(find.text('Örnek etkinlik'), findsOneWidget);
    expect(find.text('12 Aralık 2026'), findsOneWidget);
    expect(find.text('Yaklaşan'), findsOneWidget);
    expect(find.byType(TfIconButton), findsOneWidget);
  });

  for (final size in TfTestSizes.all) {
    testWidgets('uzun metinle taşma yok — ${size.width}', (tester) async {
      await tester.pumpApp(
        TfListRow(
          title: 'Çok uzun bir etkinlik başlığı ' * 5,
          subtitle: 'Açıklama ' * 10,
          actions: [
            TfIconButton(
              icon: TfIcons.delete,
              label: 'Sil',
              onPressed: () {},
            ),
          ],
        ),
        size: size,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('etkileşim alanı en az dokunma hedefidir', (tester) async {
    await tester.pumpApp(
      TfListRow(
        title: 'Etkinlik',
        actions: [
          TfIconButton(icon: TfIcons.edit, label: 'Düzenle', onPressed: () {}),
        ],
      ),
    );
    expect(
      tester.getSize(find.byType(TfIconButton)).height,
      greaterThanOrEqualTo(TfSizes.tapTarget),
    );
  });
}
