import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/section/about_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/about_checklist_card.dart';
import 'package:gu_teknofest/features/landing/view/widget/about_step_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  Widget buildSection() => const SingleChildScrollView(child: AboutSection());

  const connectorKey = ValueKey('about-steps-connector');

  Set<double> stepRows(WidgetTester tester) {
    final cards = find.byType(AboutStepCard);
    expect(cards, findsNWidgets(4));
    return {
      for (var i = 0; i < 4; i++) tester.getTopLeft(cards.at(i)).dy,
    };
  }

  group('AboutSection', () {
    testWidgets('uzay görünümünde açık zeminli, 01 numaralı çerçeve', (
      tester,
    ) async {
      await tester.pumpApp(buildSection());

      final frame = tester.widget<TfSectionFrame>(find.byType(TfSectionFrame));
      expect(frame.tone, TfSectionTone.surface);
      expect(frame.number, 1);
      expect(find.byType(TfComingSoon), findsNothing);
      expect(find.text('01'), findsWidgets);
      expect(find.text(l10n.aboutEyebrow.trUpper()), findsOneWidget);
      expect(find.text(l10n.aboutTitle), findsOneWidget);
    });

    testWidgets('arkada nokta deseni ve açık zemin halkası var', (
      tester,
    ) async {
      await tester.pumpApp(buildSection());

      expect(find.byType(TfDotPattern), findsOneWidget);
      final rings = tester
          .widgetList<TfOrbitRings>(find.byType(TfOrbitRings))
          .toList();
      expect(rings.where((ring) => ring.onLight), hasLength(1));
    });

    testWidgets('iki paragraf ve kartta beş madde, beş onay ikonu görünür', (
      tester,
    ) async {
      await tester.pumpApp(buildSection());

      expect(find.text(l10n.aboutParagraph1), findsOneWidget);
      expect(find.text(l10n.aboutParagraph2), findsOneWidget);

      final card = find.byType(AboutChecklistCard);
      expect(card, findsOneWidget);
      for (final bullet in [
        l10n.aboutBullet1,
        l10n.aboutBullet2,
        l10n.aboutBullet3,
        l10n.aboutBullet4,
        l10n.aboutBullet5,
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(bullet)),
          findsOneWidget,
        );
      }

      expect(
        find.descendant(
          of: card,
          matching: find.byWidgetPredicate(
            (widget) => widget is TfIcon && widget.icon == TfIcons.check,
          ),
        ),
        findsNWidgets(5),
      );
    });

    testWidgets('dört numaralı adım kartı: ikon, numara, başlık, metin', (
      tester,
    ) async {
      await tester.pumpApp(buildSection());

      final expected = [
        (
          icon: TfIcons.group,
          title: l10n.aboutCard1Title,
          body: l10n.aboutCard1Body,
        ),
        (
          icon: TfIcons.rocket,
          title: l10n.aboutCard2Title,
          body: l10n.aboutCard2Body,
        ),
        (
          icon: TfIcons.school,
          title: l10n.aboutCard3Title,
          body: l10n.aboutCard3Body,
        ),
        (
          icon: TfIcons.trophy,
          title: l10n.aboutCard4Title,
          body: l10n.aboutCard4Body,
        ),
      ];

      final cards = tester
          .widgetList<AboutStepCard>(find.byType(AboutStepCard))
          .toList();
      expect(cards, hasLength(4));
      for (var i = 0; i < expected.length; i++) {
        expect(cards[i].icon, expected[i].icon);
        expect(cards[i].number, '0${i + 1}');
        expect(cards[i].title, expected[i].title);
        expect(cards[i].body, expected[i].body);

        final card = find.byType(AboutStepCard).at(i);
        expect(
          find.descendant(of: card, matching: find.text(expected[i].title)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text(expected[i].body)),
          findsOneWidget,
        );
      }
    });

    testWidgets('süs ikonları ekran okuyucuya bildirilmez', (tester) async {
      await tester.pumpApp(buildSection());

      final icons = tester.widgetList<TfIcon>(find.byType(TfIcon)).toList();
      expect(icons, hasLength(9));
      for (final icon in icons) {
        expect(icon.semanticLabel, isNull);
      }
    });

    testWidgets('masaüstünde paragraflar solda, liste kartı sağda', (
      tester,
    ) async {
      for (final size in [TfTestSizes.desktop, TfTestSizes.wide]) {
        await tester.pumpApp(buildSection(), size: size);

        final copy = tester.getRect(find.text(l10n.aboutParagraph1));
        final card = tester.getRect(find.byType(AboutChecklistCard));
        expect(copy.right, lessThan(card.left));
        expect(card.top, closeTo(copy.top, 1));
        // 1.1fr / .9fr: paragraf sütunu karttan geniştir.
        expect(copy.width, greaterThan(card.width));
      }
    });

    testWidgets('1024 px altında liste kartı paragrafların altında', (
      tester,
    ) async {
      for (final size in [TfTestSizes.mobile, TfTestSizes.tablet]) {
        await tester.pumpApp(buildSection(), size: size);

        final p2 = tester.getRect(find.text(l10n.aboutParagraph2));
        final card = tester.getRect(find.byType(AboutChecklistCard));
        expect(card.top, greaterThan(p2.bottom));
      }
    });

    testWidgets('kesikli bağlantı çizgisi yalnız masaüstünde', (tester) async {
      await tester.pumpApp(buildSection(), size: TfTestSizes.wide);
      expect(find.byKey(connectorKey), findsOneWidget);

      await tester.pumpApp(buildSection());
      expect(find.byKey(connectorKey), findsOneWidget);

      await tester.pumpApp(buildSection(), size: TfTestSizes.tablet);
      expect(find.byKey(connectorKey), findsNothing);

      await tester.pumpApp(buildSection(), size: TfTestSizes.mobile);
      expect(find.byKey(connectorKey), findsNothing);
    });

    testWidgets("adım sütunu 1440 ve 1024 px'te 4, 768'de 2, 320'de 1", (
      tester,
    ) async {
      await tester.pumpApp(buildSection(), size: TfTestSizes.wide);
      expect(stepRows(tester), hasLength(1));

      // Varsayılan genişlik: TfTestSizes.desktop (1024 px).
      await tester.pumpApp(buildSection());
      expect(stepRows(tester), hasLength(1));

      await tester.pumpApp(buildSection(), size: TfTestSizes.tablet);
      expect(stepRows(tester), hasLength(2));

      await tester.pumpApp(buildSection(), size: TfTestSizes.mobile);
      expect(stepRows(tester), hasLength(4));
    });

    testWidgets('kırılma sınırlarında (639↔640 ve 1023↔1024) düzen değişir', (
      tester,
    ) async {
      await tester.pumpApp(buildSection(), size: const Size(639, 800));
      expect(stepRows(tester), hasLength(4));

      await tester.pumpApp(buildSection(), size: const Size(640, 800));
      expect(stepRows(tester), hasLength(2));

      await tester.pumpApp(buildSection(), size: const Size(1023, 800));
      expect(stepRows(tester), hasLength(2));
      expect(find.byKey(connectorKey), findsNothing);

      await tester.pumpApp(buildSection(), size: const Size(1024, 800));
      expect(stepRows(tester), hasLength(1));
      expect(find.byKey(connectorKey), findsOneWidget);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size genişliğinde taşma yok', (tester) async {
        await tester.pumpApp(buildSection(), size: size);

        expect(find.byType(AboutStepCard), findsNWidgets(4));
        expect(find.byType(AboutChecklistCard), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
