import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/landing_view.dart';
import 'package:gu_teknofest/features/landing/view/section/about_section.dart';
import 'package:gu_teknofest/features/landing/view/section/events_section.dart';
import 'package:gu_teknofest/features/landing/view/section/gallery_section.dart';
import 'package:gu_teknofest/features/landing/view/section/hero_section.dart';
import 'package:gu_teknofest/features/landing/view/section/projects_section.dart';
import 'package:gu_teknofest/features/landing/view/section/socials_section.dart';
import 'package:gu_teknofest/features/landing/view/section/team_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/join_form_dialog.dart';
import 'package:gu_teknofest/features/landing/view/widget/landing_drawer.dart';
import 'package:gu_teknofest/features/landing/view/widget/landing_footer.dart';
import 'package:gu_teknofest/features/landing/view/widget/landing_header.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_shooting_star.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_app_clock.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());
  setUp(setUpTestDependencies);

  // Sayfanın kendi kaydırma alanı: ağaçtaki ilk SingleChildScrollView.
  // Bölümler kendi iç kaydırma alanlarını ekleyebilir (ör. #14).
  final pageScroll = find
      .descendant(
        of: find.byType(LandingView),
        matching: find.byType(SingleChildScrollView),
      )
      .first;

  ScrollController pageController(WidgetTester tester) =>
      tester.widget<SingleChildScrollView>(pageScroll).controller!;

  double scrollOffset(WidgetTester tester) => pageController(tester).offset;

  group('LandingView · masaüstü', () {
    testWidgets('üst barda altı bölüm linki ve Takıma Katıl butonu var', (
      tester,
    ) async {
      await tester.pumpApp(const LandingView());

      final header = find.byType(LandingHeader);
      for (final id in LandingSectionId.menu) {
        expect(
          find.descendant(of: header, matching: find.text(id.label(l10n))),
          findsOneWidget,
          reason: id.name,
        );
      }
      expect(
        find.descendant(of: header, matching: find.text(l10n.navJoin)),
        findsOneWidget,
      );
      expect(find.byTooltip(l10n.navOpenMenu), findsNothing);
    });

    testWidgets('yedi bölümün başlığı sayfada bulunur', (tester) async {
      await tester.pumpApp(const LandingView());

      // Her başlık kendi bölümünün içinde aranır: hero başlığı üst bardaki
      // marka adıyla aynı metin olduğu için sayfa genelinde aramak yetmez.
      final titles = {
        LandingSectionId.hero: (HeroSection, l10n.heroTitle),
        LandingSectionId.about: (AboutSection, l10n.aboutTitle),
        LandingSectionId.projects: (ProjectsSection, l10n.projectsTitle),
        LandingSectionId.events: (EventsSection, l10n.eventsTitle),
        LandingSectionId.gallery: (GallerySection, l10n.galleryTitle),
        LandingSectionId.team: (TeamSection, l10n.teamTitle),
        LandingSectionId.socials: (SocialsSection, l10n.socialsTitle),
      };
      expect(titles.keys, unorderedEquals(LandingSectionId.values));
      for (final MapEntry(key: id, value: (section, title)) in titles.entries) {
        expect(
          find.descendant(
            of: find.byType(section, skipOffstage: false),
            matching: find.text(title, skipOffstage: false),
            skipOffstage: false,
          ),
          findsOneWidget,
          reason: id.name,
        );
      }
    });

    testWidgets('bölüm içerikleri üst barla aynı sol hizadan başlar', (
      tester,
    ) async {
      await tester.pumpApp(const LandingView(), size: TfTestSizes.wide);

      final headerLeft = tester.getTopLeft(find.byType(TfLogo).first).dx;

      final heroTitle = find.descendant(
        of: find.byType(HeroSection),
        matching: find.text(l10n.heroTitle),
      );

      expect(tester.getTopLeft(heroTitle).dx, headerLeft);
      expect(tester.getTopLeft(find.text(l10n.aboutTitle)).dx, headerLeft);
    });

    testWidgets('bölümler önizlemedeki sırada ve bant tonlarıyla dizilir', (
      tester,
    ) async {
      await tester.pumpApp(const LandingView());

      // Hero başlıksız çerçevede gradyan zeminli koyu banttır; ardından açık /
      // koyu bantlar önizlemedeki (a-uzay) gibi dönüşümlüdür, en sonda koyu
      // alt bilgi gelir.
      final expected = <(Type, TfSectionTone)>[
        (HeroSection, TfSectionTone.dark),
        (AboutSection, TfSectionTone.surface),
        (ProjectsSection, TfSectionTone.dark),
        (EventsSection, TfSectionTone.deep),
        (GallerySection, TfSectionTone.dark),
        (TeamSection, TfSectionTone.surface),
        (SocialsSection, TfSectionTone.deep),
      ];
      final frames = tester
          .widgetList<TfSectionFrame>(
            find.byType(TfSectionFrame, skipOffstage: false),
          )
          .toList();
      expect(frames.map((f) => f.tone), [for (final e in expected) e.$2]);
      for (final (section, tone) in expected) {
        final frame = tester.widget<TfSectionFrame>(
          find.descendant(
            of: find.byType(section, skipOffstage: false),
            matching: find.byType(TfSectionFrame, skipOffstage: false),
            skipOffstage: false,
          ),
        );
        expect(frame.tone, tone, reason: '$section');
      }

      double top(Type type) =>
          tester.getTopLeft(find.byType(type, skipOffstage: false)).dy;
      final order = [
        for (final e in expected) e.$1,
        LandingFooter,
      ].map(top).toList();
      for (var i = 1; i < order.length; i++) {
        expect(order[i], greaterThan(order[i - 1]), reason: 'sıra $i');
      }
    });

    testWidgets('alt bilgi menüsü bölüme, başa dön linki en üste kaydırır', (
      tester,
    ) async {
      await tester.pumpApp(const LandingView());

      final controller = pageController(tester);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();

      final footer = find.byType(LandingFooter);
      await tester.tap(
        find.descendant(of: footer, matching: find.text(l10n.navGallery)),
      );
      await tester.pumpAndSettle();

      expect(
        scrollOffset(tester),
        lessThan(controller.position.maxScrollExtent),
      );
      expect(find.text(l10n.galleryTitle).hitTestable(), findsOneWidget);

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: footer, matching: find.text(l10n.navHome)),
      );
      await tester.pumpAndSettle();

      expect(scrollOffset(tester), 0);
    });

    testWidgets('bölüm linkine basınca sayfa o bölüme kayar', (tester) async {
      await tester.pumpApp(const LandingView());

      expect(scrollOffset(tester), 0);

      await tester.tap(
        find.descendant(
          of: find.byType(LandingHeader),
          matching: find.text(l10n.navEvents),
        ),
      );
      await tester.pumpAndSettle();

      expect(scrollOffset(tester), greaterThan(0));
      expect(find.text(l10n.eventsTitle).hitTestable(), findsOneWidget);
    });

    testWidgets('logoya basınca sayfanın başına döner', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(const LandingView());
      await tester.tap(
        find.descendant(
          of: find.byType(LandingHeader),
          matching: find.text(l10n.navTeam),
        ),
      );
      await tester.pumpAndSettle();

      // Etiket, görünür marka adıyla birleşir; bu yüzden içerme aranır.
      // Alt bilgideki "Sayfanın başına git" linki de aynı metni taşır.
      await tester.tap(
        find.descendant(
          of: find.byType(LandingHeader),
          matching: find.bySemanticsLabel(RegExp(RegExp.escape(l10n.navHome))),
        ),
      );
      await tester.pumpAndSettle();

      expect(scrollOffset(tester), 0);
      semantics.dispose();
    });

    testWidgets('sayfa kaydırılınca üst bar küçülür', (tester) async {
      await tester.pumpApp(const LandingView());

      expect(
        tester.widget<LandingHeader>(find.byType(LandingHeader)).isScrolled,
        isFalse,
      );

      await tester.drag(
        pageScroll,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<LandingHeader>(find.byType(LandingHeader)).isScrolled,
        isTrue,
      );
    });

    testWidgets('Takıma Katıl başvuru penceresini açar', (tester) async {
      await tester.pumpApp(const LandingView());

      await tester.tap(
        find.descendant(
          of: find.byType(LandingHeader),
          matching: find.text(l10n.navJoin),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TfDialog), findsOneWidget);
      expect(find.byType(JoinFormDialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TfDialog),
          matching: find.text(l10n.joinFormTitle),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'Hero butonları başvuru penceresini açar ve Projeler bölümüne kaydırır',
      (tester) async {
        await tester.pumpApp(const LandingView());

        final hero = find.byType(HeroSection);
        await tester.tap(
          find.descendant(of: hero, matching: find.text(l10n.navJoin)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.byType(JoinFormDialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TfDialog),
            matching: find.text(l10n.joinFormTitle),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip(l10n.commonClose));
        await tester.pumpAndSettle();
        expect(find.byType(TfDialog), findsNothing);

        await tester.tap(
          find.descendant(
            of: hero,
            matching: find.text(l10n.heroSecondaryAction),
          ),
        );
        await tester.pumpAndSettle();

        expect(scrollOffset(tester), greaterThan(0));
        expect(find.text(l10n.projectsTitle).hitTestable(), findsOneWidget);
      },
    );
  });

  group('LandingView · dar ekran', () {
    for (final size in [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets('$size: linkler yerine menü butonu var', (tester) async {
        await tester.pumpApp(const LandingView(), size: size);

        final header = find.byType(LandingHeader);
        expect(find.byTooltip(l10n.navOpenMenu), findsOneWidget);
        expect(
          find.descendant(of: header, matching: find.text(l10n.navProjects)),
          findsNothing,
        );
      });
    }

    testWidgets('çekmece arkası tema karartmasıyla örtülür', (tester) async {
      await tester.pumpApp(const LandingView(), size: TfTestSizes.mobile);

      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).first).drawerScrimColor,
        TfColors.light.scrim,
      );
    });

    testWidgets('menü butonu çekmeceyi açar; altı link ve buton listelenir', (
      tester,
    ) async {
      await tester.pumpApp(const LandingView(), size: TfTestSizes.mobile);

      await tester.tap(find.byTooltip(l10n.navOpenMenu));
      await tester.pumpAndSettle();

      final drawer = find.byType(LandingDrawer);
      expect(drawer, findsOneWidget);
      for (final id in LandingSectionId.menu) {
        expect(
          find.descendant(of: drawer, matching: find.text(id.label(l10n))),
          findsOneWidget,
          reason: id.name,
        );
      }
      expect(
        find.descendant(of: drawer, matching: find.text(l10n.navJoin)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('çekmeceden bölüm seçilince çekmece kapanır ve sayfa kayar', (
      tester,
    ) async {
      await tester.pumpApp(const LandingView(), size: TfTestSizes.mobile);
      await tester.tap(find.byTooltip(l10n.navOpenMenu));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(LandingDrawer),
          matching: find.text(l10n.navGallery),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LandingDrawer), findsNothing);
      expect(scrollOffset(tester), greaterThan(0));
    });

    testWidgets('kapat butonu çekmeceyi kapatır', (tester) async {
      await tester.pumpApp(const LandingView(), size: TfTestSizes.mobile);
      await tester.tap(find.byTooltip(l10n.navOpenMenu));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.navCloseMenu));
      await tester.pumpAndSettle();

      expect(find.byType(LandingDrawer), findsNothing);
    });

    testWidgets(
      'çekmecedeki Takıma Katıl çekmeceyi kapatıp başvuru penceresini açar',
      (tester) async {
        await tester.pumpApp(const LandingView(), size: TfTestSizes.mobile);
        await tester.tap(find.byTooltip(l10n.navOpenMenu));
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(
            of: find.byType(LandingDrawer),
            matching: find.text(l10n.navJoin),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LandingDrawer), findsNothing);
        expect(find.byType(TfDialog), findsOneWidget);
        expect(find.byType(JoinFormDialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TfDialog),
            matching: find.text(l10n.joinFormTitle),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('LandingView · taşma', () {
    for (final size in TfTestSizes.all) {
      testWidgets('$size genişliğinde taşma yok', (tester) async {
        await tester.pumpApp(const LandingView(), size: size);

        expect(tester.takeException(), isNull);

        final controller = pageController(tester);
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          // Yıl saatten gelir: FakeAppClock 2026-11-15.
          find.text(l10n.footerCopyright('${FakeAppClock.defaultNow.year}')),
          findsOneWidget,
        );
      });
    }
  });

  group('LandingView · hareketli arka plan (D-52)', () {
    // [type] türündeki, hero dışında kalan widget öğeleri.
    List<Element> outsideHero(Type type) {
      final inHero = find
          .descendant(
            of: find.byType(HeroSection, skipOffstage: false),
            matching: find.byType(type, skipOffstage: false),
            skipOffstage: false,
          )
          .evaluate()
          .toSet();
      return find
          .byType(type, skipOffstage: false)
          .evaluate()
          .where((element) => !inHero.contains(element))
          .toList();
    }

    // [element] altındaki süsleme ressamlarının saati.
    List<Object?> clocksUnder(WidgetTester tester, Element element) => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byElementPredicate((e) => e == element),
            matching: find.byType(CustomPaint, skipOffstage: false),
            skipOffstage: false,
          ),
        )
        .map(
          (paint) => switch (paint.painter) {
            TfStarFieldPainter(:final clock) => clock,
            TfOrbitPainter(:final clock) => clock,
            _ => null,
          },
        )
        .toList();

    void expectOnlyHeroMoves(WidgetTester tester) {
      final backdrop = find.byType(TfSpaceBackdrop, skipOffstage: false);
      expect(backdrop, findsOneWidget);
      expect(
        find.ancestor(
          of: backdrop,
          matching: find.byType(HeroSection, skipOffstage: false),
        ),
        findsOneWidget,
      );
      expect(outsideHero(TfShootingStar), isEmpty);

      final stars = outsideHero(TfStarField);
      final orbits = outsideHero(TfOrbitRings);
      // Hero dışında da yıldızlı koyu bantlar ve halkalar var: durağanlar.
      expect(stars, isNotEmpty);
      expect(orbits, isNotEmpty);
      for (final element in stars) {
        expect((element.widget as TfStarField).animated, isFalse);
        expect(clocksUnder(tester, element).nonNulls, isEmpty);
      }
      for (final element in orbits) {
        expect((element.widget as TfOrbitRings).animated, isFalse);
        expect(clocksUnder(tester, element).nonNulls, isEmpty);
      }
    }

    testWidgets("hareket yalnız hero'da; diğer bantlar, kartlar ve katılım "
        'paneli durağan', (tester) async {
      allowSpaceMotion();
      await tester.pumpApp(
        const LandingView(),
        size: TfTestSizes.wide,
        settle: false,
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.binding.hasScheduledFrame, isTrue);
      expectOnlyHeroMoves(tester);

      // Sayfanın sonuna inince (hero ekran dışı) saat durur; bölümler yine
      // durağandır.
      final controller = pageController(tester);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expectOnlyHeroMoves(tester);
    });
  });
}
