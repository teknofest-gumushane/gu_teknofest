import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_checkbox.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

Widget _wrap(Widget child) => Scaffold(
  body: Padding(padding: TfInsets.all16, child: child),
);

BoxDecoration _rowDecoration(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(TfCheckbox),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfCheckbox · etkileşim ve durumlar', () {
    testWidgets('satıra ve etikete dokunmak değeri değiştirir', (tester) async {
      var value = false;

      await tester.pumpApp(
        _wrap(
          StatefulBuilder(
            builder: (_, setState) => TfCheckbox(
              label: l10n.kvkkConsentLabel,
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

      // Etiket metnine dokunma.
      await tester.tap(find.text(l10n.kvkkConsentLabel));
      await tester.pump();
      expect(value, isTrue);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

      // Kutu bölgesine dokunma.
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(value, isFalse);
    });

    testWidgets(
      'Tab ile odaklanır, odak çerçevesi görünür ve Space değiştirir',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        var value = false;

        await tester.pumpApp(
          _wrap(
            StatefulBuilder(
              builder: (_, setState) => TfCheckbox(
                label: l10n.kvkkConsentLabel,
                value: value,
                focusNode: focusNode,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        );

        expect(focusNode.hasFocus, isFalse);
        expect(
          (_rowDecoration(tester).border! as Border).top.color,
          Colors.transparent,
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(focusNode.hasFocus, isTrue);
        final focusedBorder = (_rowDecoration(tester).border! as Border).top;
        expect(focusedBorder.color, colors.deep);
        expect(focusedBorder.width, TfSizes.focusRing);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(value, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(value, isFalse);
      },
    );

    testWidgets('onChanged null iken devre dışıdır ve soluk çizilir', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpApp(
        _wrap(
          TfCheckbox(
            label: l10n.kvkkConsentLabel,
            value: false,
            focusNode: focusNode,
            onChanged: null,
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(l10n.kvkkConsentLabel));
      expect(text.style?.color, colors.textSubtle);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('dokunma hedefi en az tapTarget yüksekliğindedir', (
      tester,
    ) async {
      await tester.pumpApp(
        _wrap(
          TfCheckbox(
            label: l10n.kvkkConsentLabel,
            value: false,
            onChanged: (_) {},
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(TfCheckbox)).height,
        greaterThanOrEqualTo(TfSizes.tapTarget),
      );
    });
  });

  group('TfCheckbox · erişilebilirlik ve hata durumu', () {
    testWidgets('Semantics checked ve label bilgisini taşır', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          _wrap(
            TfCheckbox(
              label: l10n.kvkkConsentLabel,
              value: false,
              onChanged: (_) {},
            ),
          ),
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel(l10n.kvkkConsentLabel)),
          isSemantics(
            label: l10n.kvkkConsentLabel,
            hasCheckedState: true,
            isChecked: false,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );

        await tester.pumpApp(
          _wrap(
            TfCheckbox(
              label: l10n.kvkkConsentLabel,
              value: true,
              onChanged: (_) {},
            ),
          ),
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel(l10n.kvkkConsentLabel)),
          isSemantics(
            label: l10n.kvkkConsentLabel,
            hasCheckedState: true,
            isChecked: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('errorText danger rengiyle ve liveRegion olarak görünür', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          _wrap(
            TfCheckbox(
              label: l10n.kvkkConsentLabel,
              value: false,
              onChanged: (_) {},
            ),
          ),
        );
        final heightWithoutError = tester
            .getSize(find.byType(TfCheckbox))
            .height;

        await tester.pumpApp(
          _wrap(
            TfCheckbox(
              label: l10n.kvkkConsentLabel,
              value: false,
              onChanged: (_) {},
              errorText: l10n.kvkkConsentRequired,
            ),
          ),
        );

        final errorText = tester.widget<Text>(
          find.text(l10n.kvkkConsentRequired),
        );
        expect(errorText.style?.color, colors.danger);
        expect(
          tester.getSize(find.byType(TfCheckbox)).height,
          greaterThan(heightWithoutError),
        );
        expect(
          tester.getSemantics(find.text(l10n.kvkkConsentRequired)),
          isSemantics(label: l10n.kvkkConsentRequired, isLiveRegion: true),
        );
        expect(
          tester.widget<Checkbox>(find.byType(Checkbox)).side?.color,
          colors.danger,
        );
      } finally {
        semantics.dispose();
      }
    });
  });

  group('TfCheckbox · genişlikler ve sarma', () {
    for (final size in TfTestSizes.all) {
      testWidgets('uzun etiketle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        final longLabel = [
          for (var i = 0; i < 4; i++) l10n.kvkkConsentLabel,
        ].join(' ');

        await tester.pumpApp(
          _wrap(
            TfCheckbox(
              label: longLabel,
              value: true,
              onChanged: (_) {},
              errorText: l10n.kvkkConsentRequired,
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(longLabel), findsOneWidget);
        expect(find.text(l10n.kvkkConsentRequired), findsOneWidget);
      });
    }
  });
}
