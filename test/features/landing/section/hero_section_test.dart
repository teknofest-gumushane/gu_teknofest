import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/section/hero_section.dart';
import 'package:gu_teknofest/features/landing/view/widget/hero_stats_card.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_breakpoints.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_horizon_glow.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_shooting_star.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_club_info_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;
  late FakeClubInfoRepository fake;

  const sampleInfo = ClubInfoModel(
    memberCount: 48,
    activeMemberCount: 21,
    projectCount: 3,
    isApplicationOpen: true,
  );

  setUpAll(() async => l10n = await loadL10n());

  Future<void> registerFake(FirestoreResult<ClubInfoModel> result) async {
    await ProjectDependency.reset();
    fake = FakeClubInfoRepository(result);
    GetIt.I.registerSingleton<ClubInfoRepository>(fake);
    addTearDown(ProjectDependency.reset);
  }

  Widget buildHero({
    VoidCallback? onJoin,
    ValueChanged<LandingSectionId>? onSectionSelected,
  }) => SingleChildScrollView(
    child: HeroSection(
      onJoin: onJoin ?? () {},
      onSectionSelected: onSectionSelected ?? (_) {},
    ),
  );

  group('HeroSection · içerik ve durumlar', () {
    testWidgets('dolu durumda dört istatistik ve Güncel rozeti görünür', (
      tester,
    ) async {
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(buildHero());

      expect(find.text(l10n.heroEyebrow.trUpper()), findsOneWidget);
      expect(find.text(l10n.heroTitle), findsOneWidget);
      expect(find.text(l10n.heroSubtitle), findsOneWidget);
      expect(find.text(l10n.heroStatsBadge.trUpper()), findsOneWidget);

      expect(find.text(l10n.heroStatMembers.trUpper()), findsOneWidget);
      expect(find.text('48'), findsOneWidget);
      expect(find.text(l10n.heroStatActiveMembers.trUpper()), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
      expect(find.text(l10n.heroStatProjects.trUpper()), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text(l10n.heroStatApplications.trUpper()), findsOneWidget);
      expect(find.text(l10n.heroApplicationsOpen), findsOneWidget);

      expect(find.byType(TfComingSoon), findsNothing);
      // Cam kart kalktı: istatistikler tam genişlikte, tek satırda.
      expect(
        tester.getSize(find.byType(HeroStatsCard)).width,
        greaterThan(TfSizes.proseMaxWidth),
      );
      expect(
        find.byKey(const ValueKey('hero-stat-live-dot')),
        findsOneWidget,
      );
    });

    testWidgets('başvurular kapalıyken Kapalı yazar', (tester) async {
      await registerFake(
        const FirebaseSuccess(
          ClubInfoModel(
            memberCount: 48,
            activeMemberCount: 21,
            projectCount: 3,
          ),
        ),
      );
      await tester.pumpApp(buildHero());

      expect(find.text(l10n.heroApplicationsClosed), findsOneWidget);
      expect(find.text(l10n.heroApplicationsOpen), findsNothing);
      expect(find.byKey(const ValueKey('hero-stat-live-dot')), findsNothing);
    });

    testWidgets('proje sayısı sıfır olduğunda 0 gösterilir', (tester) async {
      await registerFake(
        const FirebaseSuccess(
          ClubInfoModel(
            memberCount: 48,
            activeMemberCount: 21,
            isApplicationOpen: true,
          ),
        ),
      );
      await tester.pumpApp(buildHero());

      expect(find.text(l10n.heroStatProjects.trUpper()), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('büyük sayılar Türkçe binlik ayırıcı ile biçimlenir', (
      tester,
    ) async {
      await registerFake(
        const FirebaseSuccess(
          ClubInfoModel(
            memberCount: 1250,
            activeMemberCount: 21,
            projectCount: 3,
            isApplicationOpen: true,
          ),
        ),
      );
      await tester.pumpApp(buildHero());

      expect(find.text('1.250'), findsOneWidget);
    });

    testWidgets(
      'hata durumunda mesaj ve tekrar dene görünür, başlık ve butonlar kalır',
      (tester) async {
        await registerFake(const FirebaseFailure(FirestoreError.unavailable));
        await tester.pumpApp(buildHero());

        expect(find.byType(TfErrorState), findsOneWidget);
        expect(
          tester.widget<TfErrorState>(find.byType(TfErrorState)).onBrand,
          isTrue,
        );
        expect(find.text(l10n.heroStatsError), findsOneWidget);
        expect(find.text(l10n.commonRetry), findsOneWidget);
        expect(find.text(l10n.heroEyebrow.trUpper()), findsOneWidget);
        expect(find.text(l10n.heroTitle), findsOneWidget);
        expect(find.text(l10n.heroSubtitle), findsOneWidget);
        expect(find.text(l10n.navJoin), findsOneWidget);
        expect(find.text(l10n.heroSecondaryAction), findsOneWidget);
        expect(fake.fetchCount, 1);

        fake.result = const FirebaseSuccess(sampleInfo);
        await tester.tap(find.text(l10n.commonRetry));
        await tester.pumpAndSettle();

        expect(fake.fetchCount, 2);
        expect(find.byType(TfErrorState), findsNothing);
        expect(find.text('48'), findsOneWidget);
      },
    );

    testWidgets(
      'yüklenirken TfLoadingState görünür, başlık ve butonlar görünür kalır',
      (tester) async {
        await registerFake(const FirebaseSuccess(sampleInfo));
        final completer = Completer<FirestoreResult<ClubInfoModel>>();
        fake.pending = completer;

        await tester.pumpApp(buildHero(), settle: false);
        await tester.pump();

        expect(find.byType(TfLoadingState), findsOneWidget);
        expect(
          tester.widget<TfLoadingState>(find.byType(TfLoadingState)).onBrand,
          isTrue,
        );
        expect(find.text(l10n.heroEyebrow.trUpper()), findsOneWidget);
        expect(find.text(l10n.heroTitle), findsOneWidget);
        expect(find.text(l10n.navJoin), findsOneWidget);
        expect(find.text(l10n.heroSecondaryAction), findsOneWidget);

        completer.complete(const FirebaseSuccess(sampleInfo));
        await tester.pumpAndSettle();

        expect(find.byType(TfLoadingState), findsNothing);
        expect(find.text('48'), findsOneWidget);
      },
    );
  });

  group('HeroSection · butonlar ve erişilebilirlik', () {
    testWidgets('iki buton doğru geri çağırımları tetikler', (tester) async {
      await registerFake(const FirebaseSuccess(sampleInfo));
      var joinCalls = 0;
      final selected = <LandingSectionId>[];

      await tester.pumpApp(
        buildHero(
          onJoin: () => joinCalls++,
          onSectionSelected: selected.add,
        ),
      );

      final primaryButton = tester.widget<TfButton>(
        find.widgetWithText(TfButton, l10n.navJoin),
      );
      final secondaryButton = tester.widget<TfButton>(
        find.widgetWithText(TfButton, l10n.heroSecondaryAction),
      );
      expect(primaryButton.variant, TfButtonVariant.primary);
      expect(primaryButton.onBrand, isTrue);
      expect(primaryButton.size, TfButtonSize.large);
      expect(primaryButton.glow, isTrue);
      expect(primaryButton.trailingIcon, isNotNull);
      expect(secondaryButton.variant, TfButtonVariant.ghost);
      expect(secondaryButton.size, TfButtonSize.large);

      await tester.tap(find.text(l10n.navJoin));
      await tester.pump();
      expect(joinCalls, 1);

      await tester.tap(find.text(l10n.heroSecondaryAction));
      await tester.pump();
      expect(selected, [LandingSectionId.projects]);
    });

    testWidgets('butonlar klavye (Tab + Enter) ile çalışır', (tester) async {
      await registerFake(const FirebaseSuccess(sampleInfo));
      var joinCalls = 0;
      final selected = <LandingSectionId>[];

      await tester.pumpApp(
        buildHero(
          onJoin: () => joinCalls++,
          onSectionSelected: selected.add,
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(joinCalls, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(selected, [LandingSectionId.projects]);
    });

    testWidgets(
      'her istatistik ekran okuyucuya "etiket: değer" olarak tek parça okunur',
      (tester) async {
        await registerFake(const FirebaseSuccess(sampleInfo));
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpApp(buildHero());

          expect(
            find.bySemanticsLabel(
              l10n.heroStatSemantics(l10n.heroStatMembers, '48'),
            ),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(
              l10n.heroStatSemantics(l10n.heroStatActiveMembers, '21'),
            ),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(
              l10n.heroStatSemantics(l10n.heroStatProjects, '3'),
            ),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(
              l10n.heroStatSemantics(
                l10n.heroStatApplications,
                l10n.heroApplicationsOpen,
              ),
            ),
            findsOneWidget,
          );
        } finally {
          semantics.dispose();
        }
      },
    );
  });

  group('HeroSection · duyarlı yerleşim ve taşma', () {
    const denseInfo = ClubInfoModel(
      memberCount: 1250,
      activeMemberCount: 840,
      projectCount: 12,
    );

    for (final size in TfTestSizes.all) {
      testWidgets('$size genişliğinde taşma yok', (tester) async {
        await registerFake(const FirebaseSuccess(denseInfo));
        await tester.pumpApp(buildHero(), size: size);

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets("320 px'te hata durumunda taşma yok", (tester) async {
      await registerFake(const FirebaseFailure(FirestoreError.unavailable));
      await tester.pumpApp(buildHero(), size: TfTestSizes.mobile);

      expect(find.byType(TfErrorState), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final size in [
      TfTestSizes.mobile,
      const Size(TfBreakpoints.tablet - 1, 800),
    ]) {
      testWidgets(
        '$size: butonlar alt alta tam genişlikte, istatistikler 2 × 2 sıralanır',
        (tester) async {
          await registerFake(const FirebaseSuccess(denseInfo));
          await tester.pumpApp(buildHero(), size: size);

          final primaryFinder = find.widgetWithText(TfButton, l10n.navJoin);
          final secondaryFinder = find.widgetWithText(
            TfButton,
            l10n.heroSecondaryAction,
          );
          expect(tester.widget<TfButton>(primaryFinder).expand, isTrue);
          expect(tester.widget<TfButton>(secondaryFinder).expand, isTrue);

          final primaryRect = tester.getRect(primaryFinder);
          final secondaryRect = tester.getRect(secondaryFinder);
          expect(secondaryRect.top, greaterThanOrEqualTo(primaryRect.bottom));
          expect(primaryRect.width, secondaryRect.width);

          final members = tester.getTopLeft(
            find.text(l10n.heroStatMembers.trUpper()),
          );
          final active = tester.getTopLeft(
            find.text(l10n.heroStatActiveMembers.trUpper()),
          );
          final projects = tester.getTopLeft(
            find.text(l10n.heroStatProjects.trUpper()),
          );
          final apps = tester.getTopLeft(
            find.text(l10n.heroStatApplications.trUpper()),
          );

          expect(members.dy, active.dy);
          expect(active.dx, greaterThan(members.dx));
          expect(projects.dy, apps.dy);
          expect(apps.dx, greaterThan(projects.dx));
          expect(projects.dy, greaterThan(members.dy));
          expect(tester.takeException(), isNull);
        },
      );
    }

    for (final size in [
      const Size(TfBreakpoints.tablet, 800),
      TfTestSizes.tablet,
    ]) {
      testWidgets(
        '$size: butonlar yan yana, dört istatistik tek satırda ve taşma yok',
        (tester) async {
          await registerFake(const FirebaseSuccess(denseInfo));
          await tester.pumpApp(buildHero(), size: size);

          final primaryFinder = find.widgetWithText(TfButton, l10n.navJoin);
          final secondaryFinder = find.widgetWithText(
            TfButton,
            l10n.heroSecondaryAction,
          );
          expect(tester.widget<TfButton>(primaryFinder).expand, isFalse);
          expect(tester.widget<TfButton>(secondaryFinder).expand, isFalse);

          final primaryRect = tester.getRect(primaryFinder);
          final secondaryRect = tester.getRect(secondaryFinder);
          expect(primaryRect.top, secondaryRect.top);
          expect(secondaryRect.left, greaterThan(primaryRect.right));

          final members = tester.getTopLeft(
            find.text(l10n.heroStatMembers.trUpper()),
          );
          final active = tester.getTopLeft(
            find.text(l10n.heroStatActiveMembers.trUpper()),
          );
          final projects = tester.getTopLeft(
            find.text(l10n.heroStatProjects.trUpper()),
          );
          final apps = tester.getTopLeft(
            find.text(l10n.heroStatApplications.trUpper()),
          );

          expect(members.dy, active.dy);
          expect(active.dy, projects.dy);
          expect(projects.dy, apps.dy);
          expect(active.dx, greaterThan(members.dx));
          expect(projects.dx, greaterThan(active.dx));
          expect(apps.dx, greaterThan(projects.dx));
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('HeroSection · uzay görünümü', () {
    testWidgets('yıldızlar, ufuk ışıması ve büyük yay çizilir', (tester) async {
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(buildHero(), size: TfTestSizes.wide);

      final hero = find.byType(HeroSection);
      expect(
        find.descendant(of: hero, matching: find.byType(TfStarField)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.byType(TfHorizonGlow)),
        findsOneWidget,
      );
      // Yay halkası + yörünge kompozisyonu.
      expect(
        find.descendant(of: hero, matching: find.byType(TfOrbitRings)),
        findsNWidgets(2),
      );
    });

    for (final size in [TfTestSizes.desktop, TfTestSizes.wide]) {
      testWidgets('$size: logo yörüngesi sağda görünür', (tester) async {
        await registerFake(const FirebaseSuccess(sampleInfo));
        await tester.pumpApp(buildHero(), size: size);

        final orbit = find.byKey(const ValueKey('hero-orbit'));
        expect(orbit, findsOneWidget);
        final orbitRect = tester.getRect(orbit);
        expect(orbitRect.width, lessThanOrEqualTo(TfSizes.heroOrbitMaxSize));
        expect(orbitRect.width, orbitRect.height);
        expect(
          orbitRect.left,
          greaterThan(tester.getTopRight(find.text(l10n.heroTitle)).dx),
        );
      });
    }

    for (final size in [TfTestSizes.mobile, TfTestSizes.tablet]) {
      testWidgets('$size: logo yörüngesi gizlenir', (tester) async {
        await registerFake(const FirebaseSuccess(sampleInfo));
        await tester.pumpApp(buildHero(), size: size);

        expect(find.byKey(const ValueKey('hero-orbit')), findsNothing);
      });
    }

    testWidgets('en az ekran yüksekliği eksi üst bar payı kadar uzundur', (
      tester,
    ) async {
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(buildHero(), size: TfTestSizes.wide);

      expect(
        tester.getSize(find.byType(HeroSection)).height,
        greaterThanOrEqualTo(
          TfTestSizes.wide.height - TfSizes.heroHeaderAllowance,
        ),
      );
    });

    testWidgets('başlık ekran okuyucuya başlık olarak bildirilir', (
      tester,
    ) async {
      await registerFake(const FirebaseSuccess(sampleInfo));
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpApp(buildHero());

        expect(
          tester.getSemantics(find.text(l10n.heroTitle)),
          matchesSemantics(label: l10n.heroTitle, isHeader: true),
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('hareket azaltılmışsa içerik baştan görünür', (tester) async {
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: buildHero(),
          ),
        ),
        settle: false,
      );
      await tester.pump();

      final opacities = tester.widgetList<FadeTransition>(
        find.descendant(
          of: find.byType(HeroSection),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(opacities, isNotEmpty);
      expect(opacities.every((fade) => fade.opacity.value == 1), isTrue);
    });
  });

  group('HeroSection · hareketli arka plan (D-52)', () {
    // Hero'nun süsleme ressamları (yıldız alanı ve yörünge).
    List<CustomPainter> decorPainters(WidgetTester tester) => [
      for (final type in [TfStarField, TfOrbitRings, TfShootingStar])
        ...tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(type),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.painter!),
    ];

    ValueListenable<double>? clockOf(CustomPainter painter) =>
        switch (painter) {
          TfStarFieldPainter(:final clock) => clock,
          TfOrbitPainter(:final clock) => clock,
          TfShootingStarPainter(:final clock) => clock,
          _ => null,
        };

    for (final size in TfTestSizes.all) {
      testWidgets('$size: hareket sürerken taşma yok', (tester) async {
        allowSpaceMotion();
        await registerFake(const FirebaseSuccess(sampleInfo));
        await tester.pumpApp(buildHero(), size: size, settle: false);
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }

        expect(tester.takeException(), isNull);
        expect(find.byType(TfSpaceBackdrop), findsOneWidget);
        expect(tester.binding.hasScheduledFrame, isTrue);
      });
    }

    testWidgets('yıldızlar, yörünge gezegenleri ve kayan yıldız aynı saati '
        'dinler; yalnız hero hareketlidir', (tester) async {
      allowSpaceMotion();
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(buildHero(), size: TfTestSizes.wide, settle: false);
      await tester.pump();

      final hero = find.byType(HeroSection);
      expect(
        tester
            .widget<TfStarField>(
              find.descendant(of: hero, matching: find.byType(TfStarField)),
            )
            .animated,
        isTrue,
      );
      final orbits = tester.widgetList<TfOrbitRings>(
        find.descendant(of: hero, matching: find.byType(TfOrbitRings)),
      );
      // Logo yörüngesi hareketli, sol üstteki büyük yay durağan.
      expect(orbits.where((o) => o.animated), hasLength(1));
      expect(orbits.where((o) => !o.animated), hasLength(1));

      final painters = decorPainters(tester);
      final clocks = painters.map(clockOf).nonNulls.toSet();
      expect(clocks, hasLength(1));
      final clock = clocks.single;

      // Yıldız alanı, logo yörüngesinin gezegen katmanı ve kayan yıldız aynı
      // saate bağlı.
      expect(
        painters.whereType<TfStarFieldPainter>().single.clock,
        same(clock),
      );
      final movingOrbits = painters.whereType<TfOrbitPainter>().where(
        (p) => p.clock != null,
      );
      expect(movingOrbits, hasLength(1));
      expect(movingOrbits.single.clock, same(clock));
      expect(movingOrbits.single.planets, TfDecor.heroPlanets);
      expect(movingOrbits.single.rings, isEmpty);
      expect(
        painters.whereType<TfShootingStarPainter>().single.clock,
        same(clock),
      );
      // Durağan yörünge katmanları: büyük yay ve logo yörüngesinin halkaları
      // (halkalar her karede yeniden çizilmez).
      final stillOrbits = painters.whereType<TfOrbitPainter>().where(
        (p) => p.clock == null,
      );
      expect(stillOrbits, hasLength(2));
      expect(stillOrbits.every((p) => p.planets.isEmpty), isTrue);
      expect(
        stillOrbits.where((p) => listEquals(p.rings, TfDecor.heroRings)),
        hasLength(1),
      );
      final before = clock.value;
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(clock.value, greaterThan(before));
    });

    testWidgets('hero tam harekette: yıldızlar kayar, ek yıldız katmanı '
        'çizilir, kayan yıldız sık geçer', (tester) async {
      allowSpaceMotion();
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(buildHero(), size: TfTestSizes.wide, settle: false);
      await tester.pump();

      expect(
        tester.widget<TfSpaceBackdrop>(find.byType(TfSpaceBackdrop)).motion,
        TfSpaceMotion.full,
      );
      final stars = decorPainters(
        tester,
      ).whereType<TfStarFieldPainter>().single;
      expect(stars.density, TfStarDensity.hero);
      expect(stars.drift, isTrue);
      expect(
        stars.movingLayers.map((layer) => layer.$1),
        contains(TfDecor.starsHeroExtra),
      );
      // Kayan yıldız katmanı kurulur (sıklığı token testinde denetlenir).
      expect(
        find.descendant(
          of: find.byType(TfShootingStar),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
    });

    testWidgets('metin ve düğmeler her karede yeniden kurulmaz', (
      tester,
    ) async {
      allowSpaceMotion();
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(buildHero(), size: TfTestSizes.wide, settle: false);
      // Belirme animasyonları (bir kez) biter.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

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
    });

    testWidgets('hareket azaltma açıkken durağan: saat yok, pumpAndSettle '
        'biter, kayan yıldız çizilmez', (tester) async {
      allowSpaceMotion();
      await registerFake(const FirebaseSuccess(sampleInfo));
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: buildHero(),
          ),
        ),
        size: TfTestSizes.wide,
      );

      expect(tester.binding.hasScheduledFrame, isFalse);
      final painters = decorPainters(tester);
      expect(painters, isNotEmpty);
      expect(painters.map(clockOf).nonNulls, isEmpty);
      expect(painters.whereType<TfShootingStarPainter>(), isEmpty);
    });

    for (final size in TfTestSizes.all) {
      testWidgets('$size: hareket azaltma açıkken taşma yok', (tester) async {
        allowSpaceMotion();
        await registerFake(const FirebaseSuccess(sampleInfo));
        await tester.pumpApp(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: buildHero(),
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('hero ekrandan çıkınca durur', (tester) async {
      allowSpaceMotion();
      await registerFake(const FirebaseSuccess(sampleInfo));
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpApp(
        SingleChildScrollView(
          controller: controller,
          child: Column(
            children: [
              HeroSection(onJoin: () {}, onSectionSelected: (_) {}),
              const SizedBox(height: 4000),
            ],
          ),
        ),
        size: TfTestSizes.wide,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);

      controller.jumpTo(3000);
      // Belirme animasyonları (bir kez) biter, ardından kare istenmez.
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
