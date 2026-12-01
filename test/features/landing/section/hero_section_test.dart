import 'dart:async';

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
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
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
      expect(find.text(l10n.heroStatsBadge), findsOneWidget);

      expect(find.text(l10n.heroStatMembers), findsOneWidget);
      expect(find.text('48'), findsOneWidget);
      expect(find.text(l10n.heroStatActiveMembers), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
      expect(find.text(l10n.heroStatProjects), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text(l10n.heroStatApplications), findsOneWidget);
      expect(find.text(l10n.heroApplicationsOpen), findsOneWidget);

      expect(find.byType(TfComingSoon), findsNothing);
      final card = tester.widget<TfCard>(
        find.descendant(
          of: find.byType(HeroStatsCard),
          matching: find.byType(TfCard),
        ),
      );
      expect(card.glass, isTrue);
      expect(
        tester.getSize(find.byType(HeroStatsCard)).width,
        lessThanOrEqualTo(TfSizes.heroStatsMaxWidth),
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

      expect(find.text(l10n.heroStatProjects), findsOneWidget);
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
      expect(secondaryButton.variant, TfButtonVariant.secondary);
      expect(secondaryButton.onBrand, isTrue);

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

          final members = tester.getTopLeft(find.text(l10n.heroStatMembers));
          final active = tester.getTopLeft(
            find.text(l10n.heroStatActiveMembers),
          );
          final projects = tester.getTopLeft(find.text(l10n.heroStatProjects));
          final apps = tester.getTopLeft(find.text(l10n.heroStatApplications));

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

          final members = tester.getTopLeft(find.text(l10n.heroStatMembers));
          final active = tester.getTopLeft(
            find.text(l10n.heroStatActiveMembers),
          );
          final projects = tester.getTopLeft(find.text(l10n.heroStatProjects));
          final apps = tester.getTopLeft(find.text(l10n.heroStatApplications));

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
}
