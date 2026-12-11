import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/core/bootstrap/tf_app.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/applications/view/admin_application_detail_view.dart';
import 'package:gu_teknofest/features/admin/applications/view/admin_applications_view.dart';
import 'package:gu_teknofest/features/admin/dashboard/view/admin_dashboard_view.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_event_form_view.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_events_view.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_item_form_view.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_view.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_member_form_view.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_members_view.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_project_form_view.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_projects_view.dart';
import 'package:gu_teknofest/features/admin/settings/view/admin_settings_view.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_shell.dart';
import 'package:gu_teknofest/features/auth/view/admin_login_view.dart';
import 'package:gu_teknofest/features/landing/view/landing_view.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/not_found_view.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

const _adminSession = SessionState(
  status: AuthStatus.signedIn,
  uid: 'admin-1',
  email: 'yonetici@ornek.test',
  isAdmin: true,
);

void main() {
  setUpAll(preloadAdminRoutes);
  setUp(setUpTestDependencies);

  testWidgets('kök adres genel sayfayı açar', (tester) async {
    final router = AppRouter.create();
    addTearDown(router.dispose);

    await tester.pumpRouter(router);

    expect(find.byType(LandingView), findsOneWidget);
    expect(const LandingRoute().location, AppPaths.landing);
  });

  testWidgets('bilinmeyen adres bulunamadı sayfasını açar', (tester) async {
    final l10n = await loadL10n();
    final router = AppRouter.create(initialLocation: '/olmayan-sayfa');
    addTearDown(router.dispose);

    await tester.pumpRouter(router);

    expect(find.byType(NotFoundView), findsOneWidget);
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
  });

  testWidgets('bulunamadı sayfasındaki buton genel sayfaya götürür', (
    tester,
  ) async {
    final l10n = await loadL10n();
    final router = AppRouter.create(initialLocation: '/olmayan-sayfa');
    addTearDown(router.dispose);
    await tester.pumpRouter(router);

    await tester.tap(find.text(l10n.notFoundBack));
    await tester.pumpAndSettle();

    expect(find.byType(LandingView), findsOneWidget);
  });

  testWidgets('TfApp kök adreste genel sayfayla açılır', (tester) async {
    tester.setScreenSize(TfTestSizes.wide);

    await tester.pumpWidget(const ProviderScope(child: TfApp()));
    await tester.pumpAndSettle();

    expect(find.byType(LandingView), findsOneWidget);
  });

  testWidgets('oturumsuz /admin giriş ekranına yönlenir ve kabuk çizilmez', (
    tester,
  ) async {
    final router = AppRouter.create(initialLocation: AppPaths.admin);
    addTearDown(router.dispose);

    await tester.pumpRouter(router);

    expect(find.byType(AdminLoginView), findsOneWidget);
    expect(find.byType(AdminShell), findsNothing);
  });

  testWidgets(
    'oturum yönetici olunca /admin/login → /admin, çıkınca geri /admin/login',
    (tester) async {
      final session = ValueNotifier<SessionState>(const SessionState());
      final router = AppRouter.create(
        initialLocation: AppPaths.adminLogin,
        session: session,
      );
      addTearDown(() {
        router.dispose();
        session.dispose();
      });

      await tester.pumpRouter(router);
      expect(find.byType(AdminLoginView), findsOneWidget);
      expect(find.byType(AdminShell), findsNothing);

      session.value = _adminSession;
      await tester.pumpAndSettle();
      expect(find.byType(AdminShell), findsOneWidget);
      expect(find.byType(AdminDashboardView), findsOneWidget);

      session.value = const SessionState();
      await tester.pumpAndSettle();
      expect(find.byType(AdminLoginView), findsOneWidget);
      expect(find.byType(AdminShell), findsNothing);
    },
  );

  test('üretilen rota location değerleri AppPaths ve sözleşmeyle aynıdır', () {
    expect(const AdminLoginRoute().location, AppPaths.adminLogin);
    expect(const AdminDashboardRoute().location, AppPaths.admin);
    expect(const AdminEventsRoute().location, AppPaths.adminEvents);
    expect(const AdminEventCreateRoute().location, AppPaths.adminEventsNew);
    expect(
      const AdminEventEditRoute(id: 'x').location,
      '/admin/events/x/edit',
    );
    expect(const AdminMembersRoute().location, AppPaths.adminMembers);
    expect(const AdminMemberCreateRoute().location, AppPaths.adminMembersNew);
    expect(
      const AdminMemberEditRoute(id: 'x').location,
      '/admin/members/x/edit',
    );
    expect(const AdminProjectsRoute().location, AppPaths.adminProjects);
    expect(const AdminProjectCreateRoute().location, AppPaths.adminProjectsNew);
    expect(
      const AdminProjectEditRoute(id: 'x').location,
      '/admin/projects/x/edit',
    );
    expect(const AdminGalleryRoute().location, AppPaths.adminGallery);
    expect(
      const AdminGalleryItemEditRoute(id: 'x').location,
      '/admin/gallery/x/edit',
    );
    expect(const AdminApplicationsRoute().location, AppPaths.adminApplications);
    expect(
      const AdminApplicationDetailRoute(id: 'x').location,
      '/admin/applications/x',
    );
    expect(const AdminSettingsRoute().location, AppPaths.adminSettings);
  });

  group('on beş admin adresi: yöneticiyle doğru ekran, oturumsuz giriş', () {
    final adminRoutes = <(String, Type, String?)>[
      (AppPaths.admin, AdminDashboardView, null),
      (AppPaths.adminEvents, AdminEventsView, null),
      (AppPaths.adminEventsNew, AdminEventFormView, null),
      ('/admin/events/x/edit', AdminEventFormView, 'x'),
      (AppPaths.adminMembers, AdminMembersView, null),
      (AppPaths.adminMembersNew, AdminMemberFormView, null),
      ('/admin/members/x/edit', AdminMemberFormView, 'x'),
      (AppPaths.adminProjects, AdminProjectsView, null),
      (AppPaths.adminProjectsNew, AdminProjectFormView, null),
      ('/admin/projects/x/edit', AdminProjectFormView, 'x'),
      (AppPaths.adminGallery, AdminGalleryView, null),
      ('/admin/gallery/x/edit', AdminGalleryItemFormView, 'x'),
      (AppPaths.adminApplications, AdminApplicationsView, null),
      ('/admin/applications/x', AdminApplicationDetailView, 'x'),
      (AppPaths.adminSettings, AdminSettingsView, null),
    ];

    for (final (path, viewType, expectedId) in adminRoutes) {
      testWidgets('yönetici $path → $viewType (id: $expectedId)', (
        tester,
      ) async {
        final session = ValueNotifier<SessionState>(_adminSession);
        final router = AppRouter.create(
          initialLocation: path,
          session: session,
        );
        addTearDown(() {
          router.dispose();
          session.dispose();
        });

        await tester.pumpRouter(router);

        expect(find.byType(AdminShell), findsOneWidget);
        expect(find.byType(viewType), findsOneWidget);

        if (viewType == AdminEventFormView) {
          expect(
            tester
                .widget<AdminEventFormView>(find.byType(AdminEventFormView))
                .id,
            expectedId,
          );
        } else if (viewType == AdminMemberFormView) {
          expect(
            tester
                .widget<AdminMemberFormView>(find.byType(AdminMemberFormView))
                .id,
            expectedId,
          );
        } else if (viewType == AdminProjectFormView) {
          expect(
            tester
                .widget<AdminProjectFormView>(find.byType(AdminProjectFormView))
                .id,
            expectedId,
          );
        } else if (viewType == AdminGalleryItemFormView) {
          expect(
            tester
                .widget<AdminGalleryItemFormView>(
                  find.byType(AdminGalleryItemFormView),
                )
                .id,
            expectedId,
          );
        } else if (viewType == AdminApplicationDetailView) {
          expect(
            tester
                .widget<AdminApplicationDetailView>(
                  find.byType(AdminApplicationDetailView),
                )
                .id,
            expectedId,
          );
        }
      });

      testWidgets('oturumsuz $path → /admin/login', (tester) async {
        final router = AppRouter.create(initialLocation: path);
        addTearDown(router.dispose);

        await tester.pumpRouter(router);

        expect(find.byType(AdminLoginView), findsOneWidget);
        expect(find.byType(AdminShell), findsNothing);
      });
    }
  });
}
