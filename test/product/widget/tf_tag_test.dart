import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

BoxDecoration _decoration(WidgetTester tester) {
  final finder = find.descendant(
    of: find.byType(TfTag),
    matching: find.byWidgetPredicate(
      (w) =>
          (w is DecoratedBox && w.decoration is BoxDecoration) ||
          w is AnimatedContainer,
    ),
  );
  final widget = tester.widget(finder.first);
  return widget is DecoratedBox
      ? widget.decoration as BoxDecoration
      : (widget as AnimatedContainer).decoration! as BoxDecoration;
}

Color? _textColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfTag, düz etiket', () {
    testWidgets('metni gösterir; zemin surface, yazı primary', (tester) async {
      await tester.pumpApp(Center(child: TfTag(label: l10n.navProjects)));

      expect(find.text(l10n.navProjects), findsOneWidget);
      expect(_decoration(tester).color, colors.surface);
      expect(_textColor(tester, l10n.navProjects), colors.primary);
    });

    testWidgets('onBrand: zemin glass, yazı onBrand', (tester) async {
      await tester.pumpApp(
        Center(child: TfTag(label: l10n.navProjects, onBrand: true)),
      );

      expect(_decoration(tester).color, colors.glass);
      expect(_textColor(tester, l10n.navProjects), colors.onBrand);
    });

    testWidgets('odaklanmaz ve buton olarak bildirilmez', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(Center(child: TfTag(label: l10n.navProjects)));

      expect(find.byType(FocusableActionDetector), findsNothing);
      expect(
        tester.getSemantics(find.text(l10n.navProjects)),
        isNot(isSemantics(isButton: true)),
      );
      semantics.dispose();
    });
  });

  group('TfTag, seçilebilir çip', () {
    late int taps;

    setUp(() => taps = 0);

    Widget chip({bool selected = false}) => Center(
      child: TfTag(
        label: l10n.navProjects,
        selected: selected,
        onSelected: () => taps++,
      ),
    );

    testWidgets('basınca onSelected çalışır', (tester) async {
      await tester.pumpApp(chip());

      await tester.tap(find.byType(TfTag));

      expect(taps, 1);
    });

    testWidgets('seçili değil: zemin card, yazı deep', (tester) async {
      await tester.pumpApp(chip());

      expect(_decoration(tester).color, colors.card);
      expect(_textColor(tester, l10n.navProjects), colors.deep);
    });

    testWidgets('seçili: zemin primary, yazı onBrand', (tester) async {
      await tester.pumpApp(chip(selected: true));

      expect(_decoration(tester).color, colors.primary);
      expect(_textColor(tester, l10n.navProjects), colors.onBrand);
    });

    testWidgets('üzerine gelince kenarlık primary olur', (tester) async {
      await tester.pumpApp(chip());
      expect(
        (_decoration(tester).border! as Border).top.color,
        colors.border,
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfTag)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(
        (_decoration(tester).border! as Border).top.color,
        colors.primary,
      );
    });

    testWidgets('dokunma alanı en az tapTarget yüksekliğinde', (tester) async {
      await tester.pumpApp(chip());

      expect(
        tester.getSize(find.byType(TfTag)).height,
        greaterThanOrEqualTo(TfSizes.tapTarget),
      );
    });

    testWidgets('Tab ile odaklanır: çerçeve deep; Enter ve Space çalışır', (
      tester,
    ) async {
      await tester.pumpApp(chip());

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final border = (_decoration(tester).border! as Border).top;
      expect(border.color, colors.deep);
      expect(border.width, TfSizes.focusRing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(taps, 2);
    });

    testWidgets('web Enter niyeti (ButtonActivateIntent) çalıştırır', (
      tester,
    ) async {
      // Flutter web'de Enter ActivateIntent değil ButtonActivateIntent
      // gönderir. VM'de Enter varsayılan eşlemeye düştüğü için niyet odaklı
      // öğeye doğrudan gönderilir.
      await tester.pumpApp(chip());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      Actions.maybeInvoke(
        primaryFocus!.context!,
        const ButtonActivateIntent(),
      );
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('ekran okuyucuya buton ve seçili durumuyla bildirilir', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpApp(chip(selected: true));
      expect(
        tester.getSemantics(find.bySemanticsLabel(l10n.navProjects)),
        isSemantics(
          label: l10n.navProjects,
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );

      await tester.pumpApp(chip());
      expect(
        tester.getSemantics(find.bySemanticsLabel(l10n.navProjects)),
        isSemantics(
          label: l10n.navProjects,
          isButton: true,
          isSelected: false,
          hasSelectedState: true,
        ),
      );
      semantics.dispose();
    });
  });

  group('TfTag, genişlikler', () {
    for (final size in TfTestSizes.all) {
      testWidgets('uzun metinle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        final long = [for (var i = 0; i < 6; i++) l10n.notFoundBody].join(' ');
        await tester.pumpApp(
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TfTag(label: long),
                TfTag(label: long, onSelected: () {}),
              ],
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
