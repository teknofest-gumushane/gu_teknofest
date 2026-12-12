import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:material_ui/material_ui.dart';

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

  group('TfTag, koyu bant (TfTagTone.band)', () {
    Widget onDark(Widget child) => ColoredBox(
      color: colors.brandDark,
      child: Center(child: child),
    );

    testWidgets('düz etiket: zemin primaryLine, kenarlık primaryLineStrong, '
        'yazı onBrand', (tester) async {
      await tester.pumpApp(
        onDark(TfTag(label: l10n.navProjects, tone: TfTagTone.band)),
      );

      final decoration = _decoration(tester);
      expect(decoration.color, colors.primaryLine);
      expect(
        (decoration.border! as Border).top.color,
        colors.primaryLineStrong,
      );
      expect(_textColor(tester, l10n.navProjects), colors.onBrand);
    });

    test('varsayılan ton açık zemindir', () {
      expect(const TfTag(label: 'x').tone, TfTagTone.light);
    });

    testWidgets('çip: saydam, bandLineStrong kenarlık, yazı onBrandMuted; '
        'hover bandLineHover, yazı onBrand', (tester) async {
      await tester.pumpApp(
        onDark(
          TfTag(
            label: l10n.navProjects,
            tone: TfTagTone.band,
            onSelected: () {},
          ),
        ),
      );

      var decoration = _decoration(tester);
      expect(decoration.color, Colors.transparent);
      expect((decoration.border! as Border).top.color, colors.bandLineStrong);
      expect(_textColor(tester, l10n.navProjects), colors.onBrandMuted);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.text(l10n.navProjects)),
      );
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      decoration = _decoration(tester);
      expect((decoration.border! as Border).top.color, colors.bandLineHover);
      expect(_textColor(tester, l10n.navProjects), colors.onBrand);
    });

    testWidgets('seçili çip: zemin card, yazı deep; ekran okuyucuya seçili', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(
        onDark(
          TfTag(
            label: l10n.navProjects,
            tone: TfTagTone.band,
            selected: true,
            onSelected: () {},
          ),
        ),
      );

      expect(_decoration(tester).color, colors.card);
      expect(_textColor(tester, l10n.navProjects), colors.deep);
      expect(
        tester.getSemantics(find.byType(TfTag)),
        isSemantics(
          label: l10n.navProjects,
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('odak: seçili değilken onBrand, seçiliyken primary kenarlık; '
        'Enter çalıştırır', (tester) async {
      var taps = 0;
      for (final selected in [false, true]) {
        await tester.pumpApp(
          onDark(
            TfTag(
              label: l10n.navProjects,
              tone: TfTagTone.band,
              selected: selected,
              onSelected: () => taps++,
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        final border = _decoration(tester).border! as Border;
        expect(
          border.top.color,
          selected ? colors.primary : colors.onBrand,
          reason: '$selected',
        );
        expect(border.top.width, TfSizes.focusRing);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
      }
      expect(taps, 2);
    });

    testWidgets('320 px genişlikte taşma yok', (tester) async {
      final long = [for (var i = 0; i < 5; i++) l10n.navProjects].join(' ');
      await tester.pumpApp(
        onDark(
          Wrap(
            children: [
              TfTag(label: long, tone: TfTagTone.band),
              TfTag(label: long, tone: TfTagTone.band, onSelected: () {}),
            ],
          ),
        ),
        size: TfTestSizes.mobile,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
