import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

/// Kartın arka planını çizen kutu.
BoxDecoration _decoration(WidgetTester tester) {
  final box = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(TfCard),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return box.decoration! as BoxDecoration;
}

/// Kartın kenarlığı (içeriğin üstüne çizilir).
BorderSide _border(WidgetTester tester) {
  final box = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(TfCard),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return ((box.foregroundDecoration! as BoxDecoration).border! as Border).top;
}

/// Kartın içeriğinin üst kenarı (yükselme kartın içine uygulanır).
double _top(WidgetTester tester) => tester
    .getTopLeft(
      find.descendant(of: find.byType(TfCard), matching: find.byType(Text)),
    )
    .dy;

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfCard, kap', () {
    testWidgets('çocuğu çizer; zemin card, kenarlık border, gölgeli', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(child: TfCard(child: Text(l10n.heroTitle))),
      );

      expect(find.text(l10n.heroTitle), findsOneWidget);
      final decoration = _decoration(tester);
      expect(decoration.color, colors.card);
      expect(decoration.boxShadow, isNotEmpty);
      expect(_border(tester).color, colors.border);
      expect(_border(tester).width, TfSizes.borderThin);
    });

    testWidgets('glass: zemin glass, kenarlık glassBorder, gölge yok', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(child: TfCard(glass: true, child: Text(l10n.heroTitle))),
      );

      final decoration = _decoration(tester);
      expect(decoration.color, colors.glass);
      expect(decoration.boxShadow, isNull);
      expect(_border(tester).color, colors.glassBorder);
    });

    testWidgets('içerik kartın köşelerine göre kırpılır', (tester) async {
      await tester.pumpApp(
        Center(child: TfCard(child: Text(l10n.heroTitle))),
      );

      final box = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(TfCard),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(box.clipBehavior, Clip.antiAlias);
    });

    testWidgets('onTap yokken odaklanmaz, buton olarak bildirilmez', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(
        Center(child: TfCard(child: Text(l10n.heroTitle))),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(find.byType(FocusableActionDetector), findsNothing);
      expect(
        tester.getSemantics(find.text(l10n.heroTitle)),
        isNot(isSemantics(isButton: true)),
      );
      semantics.dispose();
    });

    testWidgets('onTap yokken üzerine gelince yükselmez', (tester) async {
      await tester.pumpApp(
        Center(child: TfCard(child: Text(l10n.heroTitle))),
      );
      final before = _top(tester);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfCard)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_top(tester), before);
    });
  });

  group('TfCard, tıklanabilir', () {
    late int taps;

    setUp(() => taps = 0);

    Widget card() => Center(
      child: TfCard(
        onTap: () => taps++,
        semanticLabel: l10n.navProjects,
        child: Text(l10n.projectsTitle),
      ),
    );

    testWidgets('dokununca geri çağrı çalışır', (tester) async {
      await tester.pumpApp(card());

      await tester.tap(find.byType(TfCard));

      expect(taps, 1);
    });

    testWidgets('Tab ile odaklanır; odakta çerçeve primary ve kalın', (
      tester,
    ) async {
      await tester.pumpApp(card());
      expect(_border(tester).color, colors.border);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_border(tester).color, colors.primary);
      expect(_border(tester).width, TfSizes.focusRing);
    });

    testWidgets('Enter ve Space geri çağrıyı çalıştırır', (tester) async {
      await tester.pumpApp(card());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(taps, 2);
    });

    testWidgets('üzerine gelince cardLift kadar yükselir, çekilince iner', (
      tester,
    ) async {
      await tester.pumpApp(card());
      final before = _top(tester);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfCard)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_top(tester), before - TfSizes.cardLift);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_top(tester), before);
    });

    testWidgets('web Enter niyeti (ButtonActivateIntent) çalıştırır', (
      tester,
    ) async {
      // Flutter web'de Enter ActivateIntent değil ButtonActivateIntent
      // gönderir. VM'de Enter varsayılan eşlemeye düştüğü için niyet odaklı
      // öğeye doğrudan gönderilir.
      await tester.pumpApp(card());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      Actions.maybeInvoke(
        primaryFocus!.context!,
        const ButtonActivateIntent(),
      );
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('ekran okuyucuya tek buton olarak, yalnız etiketiyle', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(card());

      expect(
        tester.getSemantics(find.bySemanticsLabel(l10n.navProjects)),
        isSemantics(
          label: l10n.navProjects,
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      // İçerik ayrı (ve ikinci kez dokunulabilir) bir düğüm olarak okunmaz.
      expect(find.bySemanticsLabel(l10n.projectsTitle), findsNothing);
      semantics.dispose();
    });

    testWidgets('hareket azaltılmışsa yükselme anında olur', (tester) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: card(),
          ),
        ),
      );
      final before = _top(tester);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfCard)));
      addTearDown(mouse.removePointer);
      await tester.pump();

      expect(_top(tester), before - TfSizes.cardLift);
    });
  });

  group('TfCard, genişlikler', () {
    for (final size in TfTestSizes.all) {
      testWidgets('uzun içerikle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        await tester.pumpApp(
          SingleChildScrollView(
            child: TfCard(
              onTap: () {},
              semanticLabel: l10n.navProjects,
              child: Text(
                [for (var i = 0; i < 12; i++) l10n.notFoundBody].join(' '),
              ),
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
