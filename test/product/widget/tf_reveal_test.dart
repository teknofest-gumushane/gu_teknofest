import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_reveal.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  const topKey = ValueKey('ust-oge');
  const bottomKey = ValueKey('alt-oge');

  double opacityOf(WidgetTester tester, Key key) {
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byKey(key),
        matching: find.byType(FadeTransition),
      ),
    );
    return fade.opacity.value;
  }

  double translateYOf(WidgetTester tester, Key key) {
    final transform = tester.widget<Transform>(
      find.descendant(of: find.byKey(key), matching: find.byType(Transform)),
    );
    return transform.transform.getTranslation().y;
  }

  Widget buildScrollable({
    required ScrollController controller,
    Widget? bottomChild,
    bool disableAnimations = false,
  }) => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: disableAnimations,
      ),
      child: SingleChildScrollView(
        controller: controller,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TfReveal(
              key: topKey,
              child: Text(l10n.navAbout),
            ),
            const SizedBox(height: 1400),
            TfReveal(
              key: bottomKey,
              child: bottomChild ?? Text(l10n.navProjects),
            ),
          ],
        ),
      ),
    ),
  );

  group('TfReveal', () {
    testWidgets(
      'ekrandaki öğe hemen belirir; ekran altındaki kaydırınca bir kez belirir',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpApp(buildScrollable(controller: controller));

        // Ekrandaki öğe pumpAndSettle sonrası tam görünür ve yerinde.
        expect(opacityOf(tester, topKey), 1);
        expect(translateYOf(tester, topKey), 0);

        // Ekranın altındaki öğe henüz görünmez ve revealOffset kadar aşağıda.
        expect(opacityOf(tester, bottomKey), 0);
        expect(translateYOf(tester, bottomKey), TfSizes.revealOffset);

        // Aşağı kaydırınca hareket başlar, ara karede geçiştedir, bitince 1.
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pump();
        await tester.pump(TfMotion.slow ~/ 2);

        final midOpacity = opacityOf(tester, bottomKey);
        final midOffset = translateYOf(tester, bottomKey);
        expect(midOpacity, greaterThan(0));
        expect(midOpacity, lessThan(1));
        expect(midOffset, greaterThan(0));
        expect(midOffset, lessThan(TfSizes.revealOffset));

        await tester.pumpAndSettle();
        expect(opacityOf(tester, bottomKey), 1);
        expect(translateYOf(tester, bottomKey), 0);

        // Geri kaydırıp yeniden gelince tekrar oynamaz; 1 ve 0'da kalır.
        controller.jumpTo(0);
        await tester.pump();
        expect(opacityOf(tester, bottomKey), 1);
        expect(translateYOf(tester, bottomKey), 0);

        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pump();
        expect(opacityOf(tester, bottomKey), 1);
        expect(translateYOf(tester, bottomKey), 0);
      },
    );

    testWidgets(
      'hareket azaltılmışken her iki öğe de baştan tam görünür ve yerindedir',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpApp(
          buildScrollable(controller: controller, disableAnimations: true),
          settle: false,
        );

        expect(opacityOf(tester, topKey), 1);
        expect(translateYOf(tester, topKey), 0);
        expect(opacityOf(tester, bottomKey), 1);
        expect(translateYOf(tester, bottomKey), 0);
      },
    );

    testWidgets(
      'çalışma sırasında hareket azaltma açılınca bekleyen öğe hemen belirir',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        final reduceMotion = ValueNotifier<bool>(false);
        addTearDown(reduceMotion.dispose);

        await tester.pumpApp(
          ValueListenableBuilder<bool>(
            valueListenable: reduceMotion,
            builder: (context, reduced, _) => buildScrollable(
              controller: controller,
              disableAnimations: reduced,
            ),
          ),
        );

        expect(opacityOf(tester, bottomKey), 0);
        expect(translateYOf(tester, bottomKey), TfSizes.revealOffset);

        reduceMotion.value = true;
        await tester.pump();

        expect(opacityOf(tester, bottomKey), 1);
        expect(translateYOf(tester, bottomKey), 0);
      },
    );

    testWidgets(
      'görünmezken de ekran okuyucu ve klavye odağı içeriğe ulaşır',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          final controller = ScrollController();
          addTearDown(controller.dispose);
          final focusNode = FocusNode();
          addTearDown(focusNode.dispose);
          var activated = false;

          await tester.pumpApp(
            buildScrollable(
              controller: controller,
              bottomChild: Semantics(
                container: true,
                button: true,
                label: l10n.navJoin,
                child: FocusableActionDetector(
                  focusNode: focusNode,
                  actions: {
                    ActivateIntent: CallbackAction<ActivateIntent>(
                      onInvoke: (_) {
                        activated = true;
                        return null;
                      },
                    ),
                  },
                  child: ExcludeSemantics(child: Text(l10n.navJoin)),
                ),
              ),
            ),
          );

          // Alt öğe hâlâ görünmez.
          expect(opacityOf(tester, bottomKey), 0);

          // Ekran okuyucu etiketi gerçek semantik düğümünde bulunur.
          final semanticFinder = find.bySemanticsLabel(l10n.navJoin);
          expect(semanticFinder, findsOneWidget);
          expect(
            tester.getSemantics(semanticFinder).label,
            contains(l10n.navJoin),
          );

          // Klavye odağı ve Enter etkinleştirme çalışır.
          focusNode.requestFocus();
          await tester.pump();
          expect(focusNode.hasFocus, isTrue);

          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(activated, isTrue);
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('kaydırma alanı yokken de ilk çizimde belirir', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfReveal(key: topKey, child: Text(l10n.navProjects)),
        ),
      );

      expect(opacityOf(tester, topKey), 1);
      expect(translateYOf(tester, topKey), 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'dispose sonrası kaydırma dinleyicisi ayrılır ve hata fırlatılmaz',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        final showReveals = ValueNotifier<bool>(true);
        addTearDown(showReveals.dispose);

        await tester.pumpApp(
          SingleChildScrollView(
            controller: controller,
            child: ValueListenableBuilder<bool>(
              valueListenable: showReveals,
              builder: (context, visible, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (visible)
                    TfReveal(key: topKey, child: Text(l10n.navAbout)),
                  const SizedBox(height: 1400),
                  if (visible)
                    TfReveal(key: bottomKey, child: Text(l10n.navProjects)),
                ],
              ),
            ),
          ),
          settle: false,
        );

        // İlk kare sonrası üst öğe geçişte, alt öğe kaydırma dinleyicisinde.
        await tester.pump(TfMotion.slow ~/ 2);
        final topOpacity = opacityOf(tester, topKey);
        expect(topOpacity, greaterThan(0));
        expect(topOpacity, lessThan(1));
        expect(opacityOf(tester, bottomKey), 0);

        // Kaydırma alanı canlı kalırken yalnızca TfReveal'ları ağaçtan çıkar.
        showReveals.value = false;
        await tester.pump();

        // Kaydırma konumu değiştiğinde ayrılmış dinleyici hata fırlatmamalı.
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('320 px dar ekranda uzun içerikle taşma olmaz', (tester) async {
      final long = [for (var i = 0; i < 6; i++) l10n.notFoundBody].join(' ');
      await tester.pumpApp(
        SingleChildScrollView(
          child: TfReveal(key: topKey, child: Text(long)),
        ),
        size: TfTestSizes.mobile,
      );

      expect(opacityOf(tester, topKey), 1);
      expect(tester.takeException(), isNull);
    });
  });
}
