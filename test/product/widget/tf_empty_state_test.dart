import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfEmptyState', () {
    testWidgets('başlık ve varsayılan ikon görünür; açıklama ve buton yok', (
      tester,
    ) async {
      await tester.pumpApp(TfEmptyState(title: l10n.notFoundTitle));

      expect(find.text(l10n.notFoundTitle), findsOneWidget);
      final title = tester.widget<Text>(find.text(l10n.notFoundTitle));
      expect(title.style?.color, colors.deep);

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.empty);
      expect(icon.color, colors.primary);
      expect(find.byType(TfButton), findsNothing);
    });

    testWidgets('özel ikon ve açıklama verildiğinde çizilir', (tester) async {
      await tester.pumpApp(
        TfEmptyState(
          title: l10n.notFoundTitle,
          description: l10n.notFoundBody,
          icon: TfIcons.search,
        ),
      );

      expect(find.text(l10n.notFoundTitle), findsOneWidget);
      expect(find.text(l10n.notFoundBody), findsOneWidget);
      final desc = tester.widget<Text>(find.text(l10n.notFoundBody));
      expect(desc.style?.color, colors.textMuted);

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.search);
    });

    testWidgets('boş dizgi açıklama ve boş dizgi actionLabel çizilmez', (
      tester,
    ) async {
      await tester.pumpApp(
        TfEmptyState(
          title: l10n.notFoundTitle,
          description: '',
          actionLabel: '',
          onAction: () {},
        ),
      );

      expect(
        find.descendant(
          of: find.byType(TfEmptyState),
          matching: find.byType(Text),
        ),
        findsOneWidget,
      );
      expect(find.byType(TfButton), findsNothing);
    });

    testWidgets('actionLabel var, onAction yokken buton çizilmez', (
      tester,
    ) async {
      await tester.pumpApp(
        TfEmptyState(title: l10n.notFoundTitle, actionLabel: l10n.commonRetry),
      );

      expect(find.byType(TfButton), findsNothing);
      expect(find.text(l10n.commonRetry), findsNothing);
    });

    testWidgets('onAction var, actionLabel yokken buton çizilmez', (
      tester,
    ) async {
      await tester.pumpApp(
        TfEmptyState(title: l10n.notFoundTitle, onAction: () {}),
      );

      expect(find.byType(TfButton), findsNothing);
    });

    testWidgets('actionLabel ve onAction birlikteyse buton çalışır', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        TfEmptyState(
          title: l10n.notFoundTitle,
          actionLabel: l10n.commonRetry,
          onAction: () => taps++,
        ),
      );

      await tester.tap(find.text(l10n.commonRetry));

      expect(taps, 1);
    });

    testWidgets(
      'onBrand: butonun odak çerçevesi açık zeminde deep, mor zeminde onBrand',
      (tester) async {
        for (final onBrand in [false, true]) {
          await tester.pumpApp(
            TfEmptyState(
              title: l10n.notFoundTitle,
              actionLabel: l10n.commonRetry,
              onAction: () {},
              onBrand: onBrand,
            ),
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();

          final shape =
              tester
                      .widget<Material>(
                        find.descendant(
                          of: find.byType(TfButton),
                          matching: find.byType(Material),
                        ),
                      )
                      .shape!
                  as OutlinedBorder;
          expect(
            shape.side.width,
            TfSizes.focusRing,
            reason: 'onBrand: $onBrand',
          );
          expect(
            shape.side.color,
            onBrand ? TfColors.light.onBrand : TfColors.light.deep,
            reason: 'onBrand: $onBrand',
          );
          expect(
            tester.widget<TfButton>(find.byType(TfButton)).onBrand,
            onBrand,
          );
        }
      },
    );

    testWidgets(
      'eylem butonu Tab ile odaklanır, odak çerçevesi gösterir ve Enter/Space ile çalışır',
      (tester) async {
        var taps = 0;
        await tester.pumpApp(
          TfEmptyState(
            title: l10n.notFoundTitle,
            actionLabel: l10n.commonRetry,
            onAction: () => taps++,
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(primaryFocus, isNotNull);
        final buttonMaterial = tester.widget<Material>(
          find.descendant(
            of: find.byType(TfButton),
            matching: find.byType(Material),
          ),
        );
        final shape = buttonMaterial.shape! as OutlinedBorder;
        expect(shape.side.width, TfSizes.focusRing);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(taps, 2);
      },
    );

    testWidgets(
      'ekran okuyucu başlık, açıklama ve eylem butonunu bildirir; ikon süstür',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            TfEmptyState(
              title: l10n.notFoundTitle,
              description: l10n.notFoundBody,
              actionLabel: l10n.commonRetry,
              onAction: () {},
            ),
          );

          expect(find.bySemanticsLabel(l10n.notFoundTitle), findsOneWidget);
          expect(find.bySemanticsLabel(l10n.notFoundBody), findsOneWidget);
          final icon = tester.widget<TfIcon>(find.byType(TfIcon));
          expect(icon.semanticLabel, isNull);
          expect(
            tester.getSemantics(find.byType(TfButton)),
            isSemantics(
              label: l10n.commonRetry,
              isButton: true,
              isFocusable: true,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
            ),
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('onBrand: true ile renkler marka zeminine döner', (
      tester,
    ) async {
      await tester.pumpApp(
        TfEmptyState(
          title: l10n.notFoundTitle,
          description: l10n.notFoundBody,
          onBrand: true,
        ),
      );

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.color, colors.onBrand);

      final title = tester.widget<Text>(find.text(l10n.notFoundTitle));
      expect(title.style?.color, colors.onBrand);

      final desc = tester.widget<Text>(find.text(l10n.notFoundBody));
      expect(desc.style?.color, colors.onBrandMuted);
    });

    testWidgets('240 px dar sütunda ve 320 px ekranda taşma olmaz', (
      tester,
    ) async {
      final longTitle = [
        for (var i = 0; i < 4; i++) l10n.notFoundTitle,
      ].join(' ');
      final longDesc = [
        for (var i = 0; i < 4; i++) l10n.notFoundBody,
      ].join(' ');

      await tester.pumpApp(
        Center(
          child: SizedBox(
            width: 240,
            child: SingleChildScrollView(
              child: TfEmptyState(
                title: longTitle,
                description: longDesc,
                actionLabel: l10n.commonRetry,
                onAction: () {},
              ),
            ),
          ),
        ),
        size: TfTestSizes.mobile,
      );

      expect(tester.takeException(), isNull);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok ve genişlik sınırlı: ${size.width.toInt()} px', (
        tester,
      ) async {
        final longTitle = [
          for (var i = 0; i < 6; i++) l10n.notFoundTitle,
        ].join(' ');
        final longDesc = [
          for (var i = 0; i < 6; i++) l10n.notFoundBody,
        ].join(' ');

        await tester.pumpApp(
          SingleChildScrollView(
            child: TfEmptyState(
              title: longTitle,
              description: longDesc,
              actionLabel: l10n.commonRetry,
              onAction: () {},
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
        final frameWidth = tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(TfEmptyState),
                    matching: find.byType(Padding),
                  )
                  .first,
            )
            .width;
        expect(frameWidth, lessThanOrEqualTo(TfSizes.stateMaxWidth));
      });
    }
  });
}
