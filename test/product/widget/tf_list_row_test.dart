import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

TfListRow _row({
  String title = 'Örnek etkinlik',
  bool isMuted = false,
  String? semanticLabel,
}) => TfListRow(
  title: title,
  subtitle: '12 Aralık 2026',
  isMuted: isMuted,
  semanticLabel: semanticLabel,
  actions: [
    TfIconButton(icon: TfIcons.edit, label: 'Düzenle', onPressed: () {}),
    TfIconButton(icon: TfIcons.delete, label: 'Sil', onPressed: () {}),
  ],
);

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

  testWidgets("1024 px'te tek satır; eylemler satırın sağ ucunda", (
    tester,
  ) async {
    await tester.pumpApp(_row());
    final card = tester.getRect(find.byType(TfCard));
    final title = tester.getRect(find.text('Örnek etkinlik'));
    final lastAction = tester.getRect(find.byType(TfIconButton).last);

    expect(lastAction.left, greaterThan(title.right));
    expect(lastAction.top, lessThan(title.bottom));
    expect(lastAction.right, moreOrLessEquals(card.right - TfSpacing.s16));
  });

  testWidgets("1024 px'te uzun başlık eylemlerden kalan alanın tamamını "
      'kullanır', (tester) async {
    await tester.pumpApp(_row(title: 'Çok uzun bir etkinlik başlığı ' * 8));
    final card = tester.getRect(find.byType(TfCard));
    final title = tester.getRect(find.byType(Text).first);
    final firstAction = tester.getRect(find.byType(TfIconButton).first);

    expect(title.width, greaterThan(card.width / 2));
    expect(
      firstAction.left - title.right,
      lessThanOrEqualTo(TfSpacing.s16 + 1),
    );
  });

  testWidgets("320 px'te eylemler metnin altında ve sağa yaslı", (
    tester,
  ) async {
    await tester.pumpApp(_row(), size: TfTestSizes.mobile);
    final card = tester.getRect(find.byType(TfCard));
    final subtitle = tester.getRect(find.text('12 Aralık 2026'));
    final lastAction = tester.getRect(find.byType(TfIconButton).last);

    expect(lastAction.top, greaterThanOrEqualTo(subtitle.bottom));
    expect(lastAction.right, moreOrLessEquals(card.right - TfSpacing.s16));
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

  testWidgets('isMuted başlık ve alt başlığı textSubtle yapar', (tester) async {
    await tester.pumpApp(_row(isMuted: true));
    final colors = tester.element(find.byType(TfListRow)).tf.colors;
    final title = tester.widget<Text>(find.text('Örnek etkinlik'));
    final subtitle = tester.widget<Text>(find.text('12 Aralık 2026'));
    expect(title.style?.color, colors.textSubtle);
    expect(subtitle.style?.color, colors.textSubtle);
  });

  testWidgets('Semantics etiketi semanticLabel, yoksa başlıktır', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(_row(semanticLabel: 'Etkinlik: Örnek'));
    expect(find.bySemanticsLabel(RegExp('^Etkinlik: Örnek')), findsOneWidget);

    await tester.pumpApp(_row());
    expect(find.bySemanticsLabel(RegExp('^Örnek etkinlik')), findsWidgets);
    handle.dispose();
  });

  testWidgets('eylem düğmeleri Tab ile ayrı ayrı odaklanır', (tester) async {
    await tester.pumpApp(_row());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    String? focusedLabel() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<TfIconButton>()
        ?.label;
    expect(focusedLabel(), 'Düzenle');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focusedLabel(), 'Sil');
  });
}
