import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/section/about_section.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  Widget buildSection() => const SingleChildScrollView(child: AboutSection());

  Set<double> cardRows(WidgetTester tester) {
    final cards = find.byType(TfCard);
    expect(cards, findsNWidgets(4));
    return {
      for (var i = 0; i < 4; i++) tester.getTopLeft(cards.at(i)).dy,
    };
  }

  group('AboutSection', () {
    testWidgets('TfSectionFrame korunur, TfComingSoon yoktur', (tester) async {
      await tester.pumpApp(buildSection());

      expect(find.byType(TfSectionFrame), findsOneWidget);
      expect(find.byType(TfComingSoon), findsNothing);
      expect(find.text(l10n.aboutEyebrow.trUpper()), findsOneWidget);
      expect(find.text(l10n.aboutTitle), findsOneWidget);
    });

    testWidgets('iki paragraf, beş madde ve beş onay ikonu görünür', (
      tester,
    ) async {
      await tester.pumpApp(buildSection());

      expect(find.text(l10n.aboutParagraph1), findsOneWidget);
      expect(find.text(l10n.aboutParagraph2), findsOneWidget);

      for (final bullet in [
        l10n.aboutBullet1,
        l10n.aboutBullet2,
        l10n.aboutBullet3,
        l10n.aboutBullet4,
        l10n.aboutBullet5,
      ]) {
        expect(find.text(bullet), findsOneWidget);
      }

      expect(
        find.byWidgetPredicate(
          (widget) => widget is TfIcon && widget.icon == TfIcons.check,
        ),
        findsNWidgets(5),
      );
    });

    testWidgets('dört tıklanamaz kart, başlıkları, metinleri ve ikonları var', (
      tester,
    ) async {
      await tester.pumpApp(buildSection());

      final cards = tester.widgetList<TfCard>(find.byType(TfCard)).toList();
      expect(cards, hasLength(4));
      for (final card in cards) {
        expect(card.onTap, isNull);
      }

      final expectedCards = [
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

      final cardFinder = find.byType(TfCard);
      for (var i = 0; i < expectedCards.length; i++) {
        final expected = expectedCards[i];
        final card = cardFinder.at(i);
        expect(
          find.descendant(of: card, matching: find.text(expected.title)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text(expected.body)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.byWidgetPredicate(
              (widget) => widget is TfIcon && widget.icon == expected.icon,
            ),
          ),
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

    testWidgets('geniş ekranda paragraflar proseMaxWidth ile sınırlıdır', (
      tester,
    ) async {
      await tester.pumpApp(buildSection(), size: TfTestSizes.wide);

      final p1Width = tester.getSize(find.text(l10n.aboutParagraph1)).width;
      final p2Width = tester.getSize(find.text(l10n.aboutParagraph2)).width;
      expect(p1Width, lessThanOrEqualTo(TfSizes.proseMaxWidth));
      expect(p2Width, lessThanOrEqualTo(TfSizes.proseMaxWidth));
    });

    testWidgets("sütun sayısı 1440 ve 1024 px'te 4, 768'de 2, 320'de 1", (
      tester,
    ) async {
      await tester.pumpApp(buildSection(), size: TfTestSizes.wide);
      expect(cardRows(tester), hasLength(1));

      // Varsayılan genişlik: TfTestSizes.desktop (1024 px).
      await tester.pumpApp(buildSection());
      expect(cardRows(tester), hasLength(1));

      await tester.pumpApp(buildSection(), size: TfTestSizes.tablet);
      expect(cardRows(tester), hasLength(2));

      await tester.pumpApp(buildSection(), size: TfTestSizes.mobile);
      expect(cardRows(tester), hasLength(4));
    });

    testWidgets('kırılma sınırlarında (639↔640 ve 1023↔1024) düzen değişir', (
      tester,
    ) async {
      await tester.pumpApp(buildSection(), size: const Size(639, 800));
      expect(cardRows(tester), hasLength(4));

      await tester.pumpApp(buildSection(), size: const Size(640, 800));
      expect(cardRows(tester), hasLength(2));

      await tester.pumpApp(buildSection(), size: const Size(1023, 800));
      expect(cardRows(tester), hasLength(2));

      await tester.pumpApp(buildSection(), size: const Size(1024, 800));
      expect(cardRows(tester), hasLength(1));
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size genişliğinde taşma yok', (tester) async {
        await tester.pumpApp(buildSection(), size: size);

        expect(find.byType(TfCard), findsNWidgets(4));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
