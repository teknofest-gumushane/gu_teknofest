import 'package:flutter/foundation.dart';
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
import 'package:gu_teknofest/features/landing/view/widget/join_panel.dart';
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
    // Yalnız göz kırpan koyu bantlar (her birinin kendi saati var).
    final twinkleBands = <String, Finder>{
      'Projeler': find.byType(ProjectsSection, skipOffstage: false),
      'Sosyal medya': find.byType(SocialsSection, skipOffstage: false),
      'Katılım paneli': find.byType(JoinPanel, skipOffstage: false),
      'Alt bilgi': find.byType(LandingFooter, skipOffstage: false),
    };
    // #125'ten önce yıldızı olmayan bantlar: yıldızlar yalnız saat
    // çalışırken çizilir, hareket azaltmada görüntü bugünküyle aynı kalır.
    const motionOnlyBands = {'Projeler', 'Alt bilgi'};
    final hero = find.byType(HeroSection, skipOffstage: false);

    Finder under(Finder parent, Type type) => find.descendant(
      of: parent,
      matching: find.byType(type, skipOffstage: false),
      skipOffstage: false,
    );

    // [parent] altındaki tek TfSpaceBackdrop.
    TfSpaceBackdrop backdropOf(WidgetTester tester, Finder parent) =>
        tester.widget<TfSpaceBackdrop>(under(parent, TfSpaceBackdrop));

    // [element] altındaki süsleme ressamları.
    List<CustomPainter> paintersUnder(WidgetTester tester, Element element) =>
        tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byElementPredicate((e) => e == element),
                matching: find.byType(CustomPaint, skipOffstage: false),
                skipOffstage: false,
              ),
            )
            .map((paint) => paint.painter)
            .nonNulls
            .toList();

    Object? clockOf(CustomPainter painter) => switch (painter) {
      TfStarFieldPainter(:final clock) => clock,
      TfOrbitPainter(:final clock) => clock,
      TfShootingStarPainter(:final clock) => clock,
      _ => null,
    };

    // [parent] altındaki (tek) yıldız alanının saati.
    ValueListenable<double>? starClock(WidgetTester tester, Finder parent) {
      final painters = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: under(parent, TfStarField),
              matching: find.byType(CustomPaint, skipOffstage: false),
              skipOffstage: false,
            ),
          )
          .map((paint) => paint.painter! as TfStarFieldPainter)
          .toList();
      return painters.first.clock;
    }

    // [parents] dışında kalan [type] öğeleri.
    List<Element> outside(List<Finder> parents, Type type) {
      final inside = {
        for (final parent in parents) ...under(parent, type).evaluate(),
      };
      return find
          .byType(type, skipOffstage: false)
          .evaluate()
          .where((element) => !inside.contains(element))
          .toList();
    }

    void expectMotionRule(WidgetTester tester, {required bool running}) {
      // Tam beş saat: hero (tam hareket) ve dört koyu bant (göz kırpma).
      expect(
        find.byType(TfSpaceBackdrop, skipOffstage: false),
        findsNWidgets(1 + twinkleBands.length),
      );
      expect(backdropOf(tester, hero).motion, TfSpaceMotion.full);
      for (final MapEntry(:key, :value) in twinkleBands.entries) {
        expect(
          backdropOf(tester, value).motion,
          TfSpaceMotion.twinkle,
          reason: key,
        );
        // Bant yıldızları hareketli ama kaymaz; kayan yıldız yok; halkalar
        // durağan.
        final stars = under(value, TfStarField).evaluate().toList();
        expect(stars, hasLength(1), reason: key);
        final field = stars.single.widget as TfStarField;
        expect(field.animated, isTrue);
        expect(field.motionOnly, motionOnlyBands.contains(key), reason: key);
        final starPainters = paintersUnder(
          tester,
          stars.single,
        ).whereType<TfStarFieldPainter>();
        if (!running && field.motionOnly) {
          // Hareket yokken bu bantlarda yıldız çizilmez (önceki görüntü).
          expect(starPainters, isEmpty, reason: key);
        } else {
          final painter = starPainters.single;
          expect(painter.clock != null, running, reason: key);
          expect(painter.drift, isFalse, reason: key);
        }
        expect(under(value, TfShootingStar), findsNothing, reason: key);
        for (final orbit in under(value, TfOrbitRings).evaluate()) {
          expect((orbit.widget as TfOrbitRings).animated, isFalse);
          expect(paintersUnder(tester, orbit).map(clockOf).nonNulls, isEmpty);
        }
      }

      // Hero: kayan yıldız katmanı, kayan yıldızlar ve ek yıldız katmanı.
      final heroStars = paintersUnder(
        tester,
        under(hero, TfStarField).evaluate().single,
      ).whereType<TfStarFieldPainter>().single;
      expect(heroStars.density, TfStarDensity.hero);
      expect(heroStars.clock != null, running);
      expect(heroStars.drift, running);
      expect(under(hero, TfShootingStar), findsOneWidget);

      // Kartlar (etkinlik, üye, hakkımızda listesi) ve diğer bantlar
      // (galeri) durağan.
      final parents = [hero, ...twinkleBands.values];
      expect(outside(parents, TfShootingStar), isEmpty);
      final stillStars = outside(parents, TfStarField);
      final stillOrbits = outside(parents, TfOrbitRings);
      expect(stillStars, isNotEmpty);
      expect(stillOrbits, isNotEmpty);
      for (final element in [...stillStars, ...stillOrbits]) {
        final widget = element.widget;
        expect(
          (widget is TfStarField && widget.animated) ||
              (widget is TfOrbitRings && widget.animated),
          isFalse,
          reason: '$widget',
        );
        expect(paintersUnder(tester, element).map(clockOf).nonNulls, isEmpty);
      }
    }

    Future<void> pumpFrames(WidgetTester tester, [int count = 10]) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets("tam hareket yalnız hero'da; Projeler, Sosyal medya, katılım "
        'paneli ve alt bilgi yalnız göz kırpar; kartlar durağan', (
      tester,
    ) async {
      allowSpaceMotion();
      await tester.pumpApp(
        const LandingView(),
        size: TfTestSizes.wide,
        settle: false,
      );
      await pumpFrames(tester);
      expect(tester.binding.hasScheduledFrame, isTrue);
      expectMotionRule(tester, running: true);

      // Sayfanın sonuna inince kural aynı.
      final controller = pageController(tester);
      controller.jumpTo(controller.position.maxScrollExtent);
      await pumpFrames(tester);
      expectMotionRule(tester, running: true);
    });

    testWidgets('her bandın saati yalnız bant ekrandayken ilerler', (
      tester,
    ) async {
      allowSpaceMotion();
      await tester.pumpApp(
        const LandingView(),
        size: TfTestSizes.wide,
        settle: false,
      );
      await pumpFrames(tester, 3);

      final bands = {'Hero': hero, ...twinkleBands};
      final clocks = {
        for (final MapEntry(:key, :value) in bands.entries)
          key: starClock(tester, value)!,
      };

      for (final MapEntry(:key, :value) in bands.entries) {
        await tester.ensureVisible(value);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final box = tester.getRect(value);
        final before = {
          for (final entry in clocks.entries) entry.key: entry.value.value,
        };
        await pumpFrames(tester, 3);

        expect(clocks[key]!.value, greaterThan(before[key]!), reason: key);
        // Ekranla kesişmeyen bantların saati donuk.
        for (final MapEntry(key: other, value: finder) in bands.entries) {
          final rect = tester.getRect(finder);
          final visible = rect.bottom > 0 && rect.top < TfTestSizes.wide.height;
          if (!visible) {
            expect(
              clocks[other]!.value,
              before[other],
              reason: '$key görünürken $other ($rect, $box)',
            );
          }
        }
      }
    });

    testWidgets('göz kırpan bantlar ekrandayken bölümler her karede yeniden '
        'kurulmaz', (tester) async {
      allowSpaceMotion();
      await tester.pumpApp(
        const LandingView(),
        size: TfTestSizes.wide,
        settle: false,
      );
      for (final band in twinkleBands.values) {
        await tester.ensureVisible(band);
        // Belirme animasyonları (bir kez) biter.
        await pumpFrames(tester);

        final rebuilt = <Widget>[];
        debugOnRebuildDirtyWidget = (element, builtOnce) =>
            rebuilt.add(element.widget);
        try {
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
        } finally {
          debugOnRebuildDirtyWidget = null;
        }
        expect(tester.binding.hasScheduledFrame, isTrue);
        expect(rebuilt, isEmpty);
      }
    });

    testWidgets('hareket azaltma açıkken her şey durağan: saat yok, kayan '
        'yıldız yok, pumpAndSettle biter', (tester) async {
      allowSpaceMotion();
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const LandingView(),
          ),
        ),
        size: TfTestSizes.wide,
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
      expectMotionRule(tester, running: false);
      final all = find.byType(CustomPaint, skipOffstage: false);
      final painters = tester
          .widgetList<CustomPaint>(all)
          .map((paint) => paint.painter)
          .nonNulls;
      expect(painters.map(clockOf).nonNulls, isEmpty);
      expect(painters.whereType<TfShootingStarPainter>(), isEmpty);

      final controller = pageController(tester);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size: hareket sürerken sayfanın hiçbir yerinde taşma '
          'yok', (tester) async {
        allowSpaceMotion();
        await tester.pumpApp(const LandingView(), size: size, settle: false);
        await pumpFrames(tester, 5);
        expect(tester.takeException(), isNull);

        final controller = pageController(tester);
        final max = controller.position.maxScrollExtent;
        for (final fraction in [0.25, 0.5, 0.75, 1.0]) {
          controller.jumpTo(max * fraction);
          await pumpFrames(tester, 5);
          expect(tester.takeException(), isNull, reason: '$fraction');
        }
      });
    }
  });
}
