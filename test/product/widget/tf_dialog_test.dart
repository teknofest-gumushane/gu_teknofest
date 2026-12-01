import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

/// Pencerenin kart yüzeyini çizen [Material].
Material _dialogSurface(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(of: find.byType(TfDialog), matching: find.byType(Material))
      .first,
);

/// Pencereyi açan bir [TfButton] içeren test sayfası.
Widget _launcherPage({
  required String openLabel,
  required String dialogTitle,
  required WidgetBuilder dialogBuilder,
  bool barrierDismissible = true,
  ValueChanged<String?>? onResult,
  Widget? extraChild,
}) => Scaffold(
  body: Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Builder(
          builder: (context) => TfButton(
            label: openLabel,
            onPressed: () async {
              final result = await showTfDialog<String>(
                context: context,
                title: dialogTitle,
                barrierDismissible: barrierDismissible,
                builder: dialogBuilder,
              );
              onResult?.call(result);
            },
          ),
        ),
        ?extraChild,
      ],
    ),
  ),
);

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('showTfDialog, açılış ve görünüm', () {
    testWidgets(
      'butona basınca başlık, gövde, scrim karartma ve kart görünür; bulanıklık yok',
      (tester) async {
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navJoin,
            dialogTitle: l10n.navMenuTitle,
            dialogBuilder: (_) => Text(l10n.notFoundBody),
          ),
        );

        await tester.tap(find.text(l10n.navJoin));
        await tester.pumpAndSettle();

        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.text(l10n.navMenuTitle), findsOneWidget);
        expect(find.text(l10n.notFoundBody), findsOneWidget);
        expect(find.byType(BackdropFilter), findsNothing);

        final surface = _dialogSurface(tester);
        expect(surface.color, colors.card);
        expect(surface.borderRadius, TfRadius.xlAll);

        final barriers = tester.widgetList<ModalBarrier>(
          find.byType(ModalBarrier),
        );
        expect(barriers.any((b) => b.color == colors.scrim), isTrue);
      },
    );

    testWidgets('hareket azaltılmışken pencere animasyonsuz açılır', (
      tester,
    ) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: _launcherPage(
              openLabel: l10n.navJoin,
              dialogTitle: l10n.navMenuTitle,
              dialogBuilder: (_) => Text(l10n.notFoundBody),
            ),
          ),
        ),
      );

      await tester.tap(find.text(l10n.navJoin));
      await tester.pump();

      expect(find.byType(TfDialog), findsOneWidget);
      final fade = tester.widget<FadeTransition>(
        find.ancestor(
          of: find.byType(TfDialog),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fade.opacity.value, 1);
    });
  });

  group('showTfDialog, kapanma yolları ve sonuç', () {
    testWidgets('kapat butonu pencereyi kapatır', (tester) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navJoin,
          dialogTitle: l10n.navMenuTitle,
          dialogBuilder: (_) => Text(l10n.notFoundBody),
        ),
      );

      await tester.tap(find.text(l10n.navJoin));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.commonClose));
      await tester.pumpAndSettle();

      expect(find.byType(TfDialog), findsNothing);
    });

    testWidgets('Esc pencereyi kapatır', (tester) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navJoin,
          dialogTitle: l10n.navMenuTitle,
          dialogBuilder: (_) => Text(l10n.notFoundBody),
        ),
      );

      await tester.tap(find.text(l10n.navJoin));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(TfDialog), findsNothing);
    });

    testWidgets(
      'dışarı dokunmak kapatır; barrierDismissible: false iken kapatmaz ama Esc kapatır',
      (tester) async {
        // Varsayılan (barrierDismissible: true)
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navJoin,
            dialogTitle: l10n.navMenuTitle,
            dialogBuilder: (_) => Text(l10n.notFoundBody),
          ),
        );

        await tester.tap(find.text(l10n.navJoin));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);

        // barrierDismissible: false
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navJoin,
            dialogTitle: l10n.navMenuTitle,
            barrierDismissible: false,
            dialogBuilder: (_) => Text(l10n.notFoundBody),
          ),
        );

        await tester.tap(find.text(l10n.navJoin));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);
      },
    );

    testWidgets('içerik Navigator.of(context).pop ile sonuç döndürür', (
      tester,
    ) async {
      String? returned;
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navJoin,
          dialogTitle: l10n.navMenuTitle,
          onResult: (value) => returned = value,
          dialogBuilder: (dialogContext) => TfButton(
            label: l10n.commonRetry,
            onPressed: () => Navigator.of(dialogContext).pop('x'),
          ),
        ),
      );

      await tester.tap(find.text(l10n.navJoin));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(find.byType(TfDialog), findsNothing);
      expect(returned, 'x');
    });
  });

  group('showTfDialog, odak ve erişilebilirlik', () {
    testWidgets(
      'açıkken odak pencere içinde kalır; kapanınca açan butona döner',
      (tester) async {
        var backgroundTaps = 0;
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navJoin,
            dialogTitle: l10n.navMenuTitle,
            dialogBuilder: (dialogContext) => TfButton(
              label: l10n.commonRetry,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            extraChild: TfButton(
              label: l10n.notFoundBack,
              onPressed: () => backgroundTaps++,
            ),
          ),
        );

        // Açan butona Tab ile odaklan ve Enter ile pencereyi aç.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final launcherNode = primaryFocus!;

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsOneWidget);

        // Pencere içinde birkaç kez Tab: odak arka plandaki butona çıkmamalı.
        for (var i = 0; i < 5; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final focusedContext = primaryFocus?.context;
          expect(focusedContext, isNotNull);
          expect(
            focusedContext!.findAncestorWidgetOfExactType<TfDialog>(),
            isNotNull,
          );
        }
        expect(backgroundTaps, 0);

        // Kapanınca odak açan butona geri döner.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);
        expect(primaryFocus, launcherNode);
      },
    );

    testWidgets(
      'içerikteki autofocus çalışır ve unfocus sonrasında da Esc kapatır',
      (tester) async {
        final childFocus = FocusNode();
        addTearDown(childFocus.dispose);

        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navJoin,
            dialogTitle: l10n.navMenuTitle,
            barrierDismissible: false,
            dialogBuilder: (_) => Focus(
              focusNode: childFocus,
              autofocus: true,
              child: Text(l10n.notFoundBody),
            ),
          ),
        );

        await tester.tap(find.text(l10n.navJoin));
        await tester.pumpAndSettle();
        expect(childFocus.hasPrimaryFocus, isTrue);

        childFocus.unfocus();
        await tester.pump();
        expect(childFocus.hasPrimaryFocus, isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);
      },
    );

    testWidgets(
      'ekran okuyucuya pencere (namesRoute/scopesRoute) ve başlık olarak bildirilir',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpApp(
          _launcherPage(
            openLabel: l10n.navJoin,
            dialogTitle: l10n.navMenuTitle,
            dialogBuilder: (_) => Text(l10n.notFoundBody),
          ),
        );

        await tester.tap(find.text(l10n.navJoin));
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(find.text(l10n.navMenuTitle)),
          isSemantics(label: l10n.navMenuTitle, isHeader: true),
        );

        final routeSemantics = tester.widget<Semantics>(
          find
              .descendant(
                of: find.byType(TfDialog),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Semantics &&
                      w.properties.scopesRoute == true &&
                      w.properties.namesRoute == true,
                ),
              )
              .first,
        );
        expect(routeSemantics.properties.label, l10n.navMenuTitle);
        semantics.dispose();
      },
    );
  });

  group('showTfDialog, uzun içerik ve genişlikler', () {
    testWidgets('uzun içerikte gövde kaydırılır, başlık görünür kalır', (
      tester,
    ) async {
      await tester.pumpApp(
        _launcherPage(
          openLabel: l10n.navJoin,
          dialogTitle: l10n.navMenuTitle,
          dialogBuilder: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 30; i++)
                Padding(
                  padding: TfInsets.all12,
                  child: Text('${l10n.notFoundBody} #$i'),
                ),
              Text(l10n.commonRetry),
            ],
          ),
        ),
        size: TfTestSizes.mobile,
      );

      await tester.tap(find.text(l10n.navJoin));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final titleTopBefore = tester.getTopLeft(find.text(l10n.navMenuTitle)).dy;
      expect(
        tester.getBottomLeft(find.text(l10n.commonRetry)).dy,
        greaterThan(TfTestSizes.mobile.height),
      );

      await tester.ensureVisible(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text(l10n.navMenuTitle)).dy,
        titleTopBefore,
      );
      expect(
        tester.getBottomLeft(find.text(l10n.commonRetry)).dy,
        lessThanOrEqualTo(TfTestSizes.mobile.height),
      );
    });

    for (final size in TfTestSizes.all) {
      testWidgets(
        'taşma yok ve genişlik dialogMaxWidth sınırında: ${size.width.toInt()} px',
        (tester) async {
          await tester.pumpApp(
            _launcherPage(
              openLabel: l10n.navJoin,
              dialogTitle: '${l10n.notFoundTitle} ${l10n.notFoundBody}',
              dialogBuilder: (_) => Text(
                [for (var i = 0; i < 6; i++) l10n.notFoundBody].join(' '),
              ),
            ),
            size: size,
          );

          await tester.tap(find.text(l10n.navJoin));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          final surfaceSize = tester.getSize(
            find
                .descendant(
                  of: find.byType(TfDialog),
                  matching: find.byType(Material),
                )
                .first,
          );
          expect(
            surfaceSize.width,
            lessThanOrEqualTo(TfSizes.dialogMaxWidth),
          );
          if (size == TfTestSizes.mobile) {
            expect(
              surfaceSize.width,
              lessThanOrEqualTo(size.width - TfSpacing.s16 * 2),
            );
          }
        },
      );
    }
  });
}
