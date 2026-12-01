import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfErrorState', () {
    testWidgets('mesaj verilmezse commonErrorMessage ve hata ikonu görünür', (
      tester,
    ) async {
      await tester.pumpApp(const TfErrorState());

      expect(find.text(l10n.commonErrorMessage), findsOneWidget);
      final text = tester.widget<Text>(find.text(l10n.commonErrorMessage));
      expect(text.style?.color, colors.textMuted);

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.error);
      expect(icon.color, colors.danger);
    });

    testWidgets('verilen özel mesajı gösterir', (tester) async {
      await tester.pumpApp(TfErrorState(message: l10n.notFoundBody));

      expect(find.text(l10n.notFoundBody), findsOneWidget);
      expect(find.text(l10n.commonErrorMessage), findsNothing);
    });

    testWidgets('onRetry yoksa buton çizilmez', (tester) async {
      await tester.pumpApp(const TfErrorState());

      expect(find.byType(TfButton), findsNothing);
      expect(find.text(l10n.commonRetry), findsNothing);
    });

    testWidgets(
      'onRetry varken Tekrar dene basınca geri çağrı bir kez çalışır',
      (
        tester,
      ) async {
        var retries = 0;
        await tester.pumpApp(TfErrorState(onRetry: () => retries++));

        await tester.tap(find.text(l10n.commonRetry));

        expect(retries, 1);
      },
    );

    testWidgets(
      'onBrand: butonun odak çerçevesi açık zeminde deep, mor zeminde onBrand',
      (tester) async {
        for (final onBrand in [false, true]) {
          await tester.pumpApp(TfErrorState(onBrand: onBrand, onRetry: () {}));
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
      'Tekrar dene butonu Tab ile odaklanır, odak çerçevesi gösterir ve Enter/Space ile çalışır',
      (tester) async {
        var retries = 0;
        await tester.pumpApp(TfErrorState(onRetry: () => retries++));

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

        expect(retries, 2);
      },
    );

    testWidgets(
      'hata mesajı liveRegion olarak, Tekrar dene buton olarak duyurulur',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(
            TfErrorState(message: l10n.notFoundBody, onRetry: () {}),
          );

          expect(
            tester.getSemantics(find.text(l10n.notFoundBody)),
            isSemantics(label: l10n.notFoundBody, isLiveRegion: true),
          );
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

    testWidgets('onBrand: true ile metin ve ikon rengi colors.onBrand olur', (
      tester,
    ) async {
      await tester.pumpApp(const TfErrorState(onBrand: true));

      final text = tester.widget<Text>(find.text(l10n.commonErrorMessage));
      expect(text.style?.color, colors.onBrand);

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.color, colors.onBrand);
    });

    testWidgets('240 px dar sütunda ve 320 px ekranda taşma olmaz', (
      tester,
    ) async {
      final longMessage = [
        for (var i = 0; i < 4; i++) l10n.commonErrorMessage,
      ].join(' ');

      await tester.pumpApp(
        Center(
          child: SizedBox(
            width: 240,
            child: SingleChildScrollView(
              child: TfErrorState(message: longMessage, onRetry: () {}),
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
        final longMessage = [
          for (var i = 0; i < 6; i++) l10n.commonErrorMessage,
        ].join(' ');

        await tester.pumpApp(
          SingleChildScrollView(
            child: TfErrorState(message: longMessage, onRetry: () {}),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
        final frameWidth = tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(TfErrorState),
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
