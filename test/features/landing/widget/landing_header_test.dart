import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/landing_header.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  setUpAll(() async => l10n = await loadL10n());

  const colors = TfColors.light;

  Widget buildHeader({
    bool isScrolled = false,
    VoidCallback? onLogoTap,
    ValueChanged<LandingSectionId>? onSectionSelected,
    VoidCallback? onJoin,
    VoidCallback? onOpenMenu,
  }) => Scaffold(
    body: Column(
      children: [
        LandingHeader(
          isScrolled: isScrolled,
          onLogoTap: onLogoTap ?? () {},
          onSectionSelected: onSectionSelected ?? (_) {},
          onJoin: onJoin ?? () {},
          onOpenMenu: onOpenMenu ?? () {},
        ),
      ],
    ),
  );

  BoxDecoration barDecoration(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(
                find.byKey(const ValueKey('landing-header-bar')),
              )
              .decoration!
          as BoxDecoration;

  Matrix4 underlineOf(WidgetTester tester, String label) => tester
      .widget<AnimatedContainer>(
        find.descendant(
          of: find.widgetWithText(TextButton, label),
          matching: find.byKey(const ValueKey('landing-nav-underline')),
        ),
      )
      .transform!;

  group('LandingHeader · masaüstü', () {
    testWidgets('altı link ve büyük, ışımalı Takıma Katıl butonu', (
      tester,
    ) async {
      final selected = <LandingSectionId>[];
      var joins = 0;
      await tester.pumpApp(
        buildHeader(onSectionSelected: selected.add, onJoin: () => joins++),
      );

      for (final id in LandingSectionId.menu) {
        await tester.tap(find.text(id.label(l10n)));
        await tester.pump();
      }
      expect(selected, LandingSectionId.menu);

      final join = tester.widget<TfButton>(find.byType(TfButton));
      expect(join.size, TfButtonSize.large);
      expect(join.glow, isTrue);
      await tester.tap(find.text(l10n.navJoin));
      await tester.pump();
      expect(joins, 1);
      expect(find.byTooltip(l10n.navOpenMenu), findsNothing);
    });

    testWidgets('üzerine gelince linkin altında kırmızı çizgi açılır', (
      tester,
    ) async {
      await tester.pumpApp(buildHeader());
      final label = l10n.navProjects;

      expect(underlineOf(tester, label).getMaxScaleOnAxis(), 1);
      expect(underlineOf(tester, label).entry(0, 0), 0);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text(label)));
      await tester.pumpAndSettle();

      expect(underlineOf(tester, label).entry(0, 0), 1);
      final underline = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.widgetWithText(TextButton, label),
          matching: find.byKey(const ValueKey('landing-nav-underline')),
        ),
      );
      expect((underline.decoration! as BoxDecoration).color, colors.accent);
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.widgetWithText(TextButton, label),
                matching: find.byKey(const ValueKey('landing-nav-underline')),
              ),
            )
            .height,
        TfSizes.accentBarThickness,
      );

      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(underlineOf(tester, label).entry(0, 0), 0);
    });

    testWidgets('klavye odağında çizgi açılır, Enter linki çalıştırır', (
      tester,
    ) async {
      final selected = <LandingSectionId>[];
      await tester.pumpApp(buildHeader(onSectionSelected: selected.add));

      // İlk durak logo, ikincisi ilk bölüm linki.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final first = LandingSectionId.menu.first.label(l10n);
      expect(underlineOf(tester, first).entry(0, 0), 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(selected, [LandingSectionId.menu.first]);
    });
  });

  group('LandingHeader · küçülme', () {
    testWidgets('kaydırınca logo dairesi küçülür, alt çizgi ve gölge gelir', (
      tester,
    ) async {
      await tester.pumpApp(buildHeader());
      final plate = find.byKey(const ValueKey('landing-header-plate'));
      expect(tester.getSize(plate).width, TfSizes.headerPlate);
      expect(barDecoration(tester).boxShadow, isEmpty);
      expect(
        (barDecoration(tester).border! as Border).bottom.color,
        Colors.transparent,
      );
      final tallHeight = tester.getSize(find.byType(LandingHeader)).height;

      await tester.pumpApp(buildHeader(isScrolled: true));
      expect(tester.getSize(plate).width, TfSizes.headerPlateSmall);
      expect(barDecoration(tester).boxShadow, TfShadows.header);
      expect(
        (barDecoration(tester).border! as Border).bottom.color,
        colors.bandLine,
      );
      expect(
        tester.getSize(find.byType(LandingHeader)).height,
        lessThan(tallHeight),
      );
    });

    testWidgets('logo beyaz dairede ve ekran okuyucuya ayrı okunmaz', (
      tester,
    ) async {
      await tester.pumpApp(buildHeader());
      final logo = tester.widget<TfLogo>(find.byType(TfLogo));
      expect(logo.plate, isTrue);
      expect(logo.decorative, isTrue);
    });

    testWidgets('mobilde logo dairesi 48 px, üniversite adı gizli', (
      tester,
    ) async {
      await tester.pumpApp(buildHeader(), size: TfTestSizes.mobile);
      expect(
        tester
            .getSize(find.byKey(const ValueKey('landing-header-plate')))
            .width,
        TfSizes.headerPlateMobile,
      );
      expect(find.text(l10n.brandUniversity), findsNothing);
      expect(find.text(l10n.brandName), findsOneWidget);
    });
  });

  group('LandingHeader · dar ekran', () {
    for (final size in [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets('$size: linkler yerine menü butonu', (tester) async {
        var opened = 0;
        await tester.pumpApp(
          buildHeader(onOpenMenu: () => opened++),
          size: size,
        );

        expect(find.text(l10n.navProjects), findsNothing);
        await tester.tap(find.byTooltip(l10n.navOpenMenu));
        await tester.pump();
        expect(opened, 1);
      });
    }

    testWidgets('menü butonu ekran okuyucuya etiketli buton olarak okunur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(buildHeader(), size: TfTestSizes.mobile);
        expect(
          find.bySemanticsLabel(l10n.navOpenMenu),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(l10n.navOpenMenu)),
          isSemantics(
            label: l10n.navOpenMenu,
            isButton: true,
            hasTapAction: true,
          ),
        );
      } finally {
        semantics.dispose();
      }
    });
  });

  group('LandingHeader · taşma', () {
    for (final size in TfTestSizes.all) {
      for (final scrolled in [false, true]) {
        testWidgets('$size (kaydırılmış: $scrolled) taşma yok', (
          tester,
        ) async {
          await tester.pumpApp(buildHeader(isScrolled: scrolled), size: size);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
