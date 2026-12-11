import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/dashboard/provider/admin_dashboard_state.dart';
import 'package:gu_teknofest/features/admin/dashboard/provider/admin_dashboard_view_model.dart';
import 'package:gu_teknofest/features/admin/dashboard/view/admin_dashboard_view.dart';
import 'package:gu_teknofest/features/admin/dashboard/view/widget/admin_stat_card.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_events_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_event_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  setUp(setUpTestDependencies);

  testWidgets('dolu durumda yedi kart ve adminStatSemantics görünür', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpApp(const Scaffold(body: AdminDashboardView()));

      expect(find.byType(AdminStatCard), findsNWidgets(7));
      expect(find.text(l10n.adminDashboardUpcomingEvents), findsOneWidget);
      expect(find.text(l10n.adminDashboardPastEvents), findsOneWidget);
      expect(find.text(l10n.adminDashboardActiveMembers), findsOneWidget);
      expect(find.text(l10n.adminDashboardMembers), findsOneWidget);
      expect(find.text(l10n.adminDashboardProjects), findsOneWidget);
      expect(find.text(l10n.adminDashboardApplications), findsOneWidget);
      expect(find.text(l10n.adminDashboardApplicationStatus), findsOneWidget);
      expect(find.text(l10n.adminDashboardQuickActions), findsOneWidget);

      // Her kart kendi alanının değerini göstermeli. Sahte verideki sayılar
      // birbirine eşit olabildiği için state birbirinden farklı değerlerle
      // değiştirilir; karışık bağlanan iki kart böylece yakalanır.
      const state = AdminDashboardState(
        upcomingEventCount: 1,
        pastEventCount: 2,
        activeMemberCount: 3,
        memberCount: 4,
        projectCount: 5,
        applicationCount: 1234,
        isApplicationOpen: true,
        hasFetched: true,
      );
      ProviderScope.containerOf(
        tester.element(find.byType(AdminDashboardView)),
      ).read(adminDashboardViewModelProvider.notifier).state = state;
      await tester.pump();

      final format = NumberFormat.decimalPattern('tr');
      final expected = <String, String>{
        l10n.adminDashboardUpcomingEvents: format.format(
          state.upcomingEventCount,
        ),
        l10n.adminDashboardPastEvents: format.format(state.pastEventCount),
        l10n.adminDashboardActiveMembers: format.format(
          state.activeMemberCount,
        ),
        l10n.adminDashboardMembers: format.format(state.memberCount),
        l10n.adminDashboardProjects: format.format(state.projectCount),
        l10n.adminDashboardApplications: format.format(state.applicationCount),
        l10n.adminDashboardApplicationStatus: l10n.adminApplicationsOpen,
      };
      final cards = tester.widgetList<AdminStatCard>(
        find.byType(AdminStatCard),
      );
      expect({for (final card in cards) card.label: card.value}, expected);
      for (final MapEntry(:key, :value) in expected.entries) {
        expect(
          find.bySemanticsLabel(l10n.adminStatSemantics(key, value)),
          findsOneWidget,
        );
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('okuma sürerken TfLoadingState görünür', (tester) async {
    final pending = Completer<FirestoreResult<List<EventModel>>>();
    final fakeEvents = FakeEventRepository(const FirebaseSuccess([]))
      ..pending = pending;
    await GetIt.I.unregister<EventRepository>();
    GetIt.I.registerSingleton<EventRepository>(fakeEvents);

    await tester.pumpApp(
      const Scaffold(body: AdminDashboardView()),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(TfLoadingState), findsOneWidget);
    expect(find.byType(AdminStatCard), findsNothing);

    pending.complete(const FirebaseSuccess([]));
    await tester.pumpAndSettle();
    expect(find.byType(AdminStatCard), findsNWidgets(7));
  });

  testWidgets('hata durumunda TfErrorState görünür ve Tekrar dene kurtarır', (
    tester,
  ) async {
    final fakeEvents = FakeEventRepository(
      const FirebaseFailure(FirestoreError.unavailable),
    );
    await GetIt.I.unregister<EventRepository>();
    GetIt.I.registerSingleton<EventRepository>(fakeEvents);

    await tester.pumpApp(const Scaffold(body: AdminDashboardView()));

    expect(find.byType(TfErrorState), findsOneWidget);
    expect(find.text(l10n.adminDashboardErrorMessage), findsOneWidget);

    fakeEvents.result = const FirebaseSuccess([]);
    await tester.tap(find.text(l10n.commonRetry));
    await tester.pumpAndSettle();

    expect(find.byType(TfErrorState), findsNothing);
    expect(find.byType(AdminStatCard), findsNWidgets(7));
  });

  testWidgets('hızlı işlem butonu ilgili ekrana götürür', (tester) async {
    final session = ValueNotifier<SessionState>(
      const SessionState(
        status: AuthStatus.signedIn,
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
    final router = AppRouter.create(
      initialLocation: AppPaths.admin,
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });

    await tester.pumpRouter(router);

    final quickActionEvents = find.descendant(
      of: find.byType(AdminDashboardView),
      matching: find.text(l10n.adminNavEvents),
    );
    await tester.ensureVisible(quickActionEvents);
    await tester.tap(quickActionEvents);
    await tester.pumpAndSettle();

    expect(find.byType(AdminEventsView), findsOneWidget);
  });

  group('genişlikler ve sütun sayısı (1 / 2 / 3)', () {
    const expectedColumns = <(Size, int)>[
      (TfTestSizes.mobile, 1),
      (TfTestSizes.tablet, 2),
      (TfTestSizes.desktop, 3),
      (TfTestSizes.wide, 3),
    ];

    for (final (size, columns) in expectedColumns) {
      testWidgets(
        '${size.width.toInt()} px genişlikte taşma yok ve $columns sütun',
        (tester) async {
          await tester.pumpApp(
            const Scaffold(body: AdminDashboardView()),
            size: size,
          );

          expect(tester.takeException(), isNull);
          final cardRects = [
            for (var i = 0; i < 7; i++)
              tester.getRect(find.byType(AdminStatCard).at(i)),
          ];
          final firstRowTop = cardRects.first.top;
          final firstRowCount = cardRects
              .where((r) => (r.top - firstRowTop).abs() < 1)
              .length;
          expect(firstRowCount, columns);
        },
      );
    }
  });
}
