import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/dashboard/view/admin_dashboard_view.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_members_view.dart';
import 'package:gu_teknofest/features/admin/shell/view/widget/admin_drawer.dart';
import 'package:gu_teknofest/features/admin/shell/view/widget/admin_side_nav.dart';
import 'package:gu_teknofest/features/admin/shell/view/widget/admin_top_bar.dart';
import 'package:gu_teknofest/features/auth/view/admin_login_view.dart';
import 'package:gu_teknofest/features/landing/view/landing_view.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/navigation/app_router.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_auth_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

const _adminSession = AdminSession(
  uid: 'admin-1',
  email: 'yonetici@ornek.test',
  isAdmin: true,
);

const _longEmail = 'cok.uzun.yonetici.eposta.adresi@gumushane.teknofest.test';

const _adminSessionState = SessionState(
  status: AuthStatus.signedIn,
  uid: 'admin-1',
  email: 'yonetici@ornek.test',
  isAdmin: true,
);

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    await preloadAdminRoutes();
    l10n = await loadL10n();
  });

  Future<FakeAuthRepository> setUpWithAuth({
    AdminSession? initialSession = _adminSession,
    bool emitInitial = true,
  }) async {
    await setUpTestDependencies();
    final fakeAuth = FakeAuthRepository(
      initialSession: initialSession,
      emitInitial: emitInitial,
    );
    await GetIt.I.unregister<AuthRepository>();
    GetIt.I.registerSingleton<AuthRepository>(fakeAuth);
    addTearDown(fakeAuth.dispose);
    return fakeAuth;
  }

  testWidgets('1024 ve 1440 px genişlikte yan menü görünür, hamburger yoktur', (
    tester,
  ) async {
    for (final size in const [TfTestSizes.desktop, TfTestSizes.wide]) {
      await setUpWithAuth();
      final session = ValueNotifier<SessionState>(_adminSessionState);
      final router = AppRouter.create(
        initialLocation: AppPaths.admin,
        session: session,
      );
      addTearDown(() {
        router.dispose();
        session.dispose();
      });

      await tester.pumpRouter(router, size: size);

      expect(find.byType(AdminSideNav), findsOneWidget);
      expect(find.byType(AdminTopBar), findsNothing);
      expect(find.byTooltip(l10n.navOpenMenu), findsNothing);
    }
  });

  testWidgets(
    '320 ve 768 px genişlikte üst bar + hamburger görünür, yan menü yok',
    (
      tester,
    ) async {
      for (final size in const [TfTestSizes.mobile, TfTestSizes.tablet]) {
        await setUpWithAuth();
        final session = ValueNotifier<SessionState>(_adminSessionState);
        final router = AppRouter.create(
          initialLocation: AppPaths.admin,
          session: session,
        );
        addTearDown(() {
          router.dispose();
          session.dispose();
        });

        await tester.pumpRouter(router, size: size);

        expect(find.byType(AdminSideNav), findsNothing);
        expect(find.byType(AdminTopBar), findsOneWidget);
        expect(find.byTooltip(l10n.navOpenMenu), findsOneWidget);
      }
    },
  );

  testWidgets(
    'yan menüden Üyeler seçilince /admin/members açılır ve öğe selected olur',
    (tester) async {
      await setUpWithAuth();
      final session = ValueNotifier<SessionState>(_adminSessionState);
      final router = AppRouter.create(
        initialLocation: AppPaths.admin,
        session: session,
      );
      addTearDown(() {
        router.dispose();
        session.dispose();
      });

      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpRouter(router);

        final navMembers = find.descendant(
          of: find.byType(AdminSideNav),
          matching: find.text(l10n.adminNavMembers),
        );
        await tester.tap(navMembers);
        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppPaths.adminMembers,
        );
        expect(find.byType(AdminMembersView), findsOneWidget);
        expect(
          tester.getSemantics(navMembers),
          isSemantics(isSelected: true),
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('çekmece seçimden sonra kapanır ve Esc tuşu çekmeceyi kapatır', (
    tester,
  ) async {
    await setUpWithAuth();
    final session = ValueNotifier<SessionState>(_adminSessionState);
    final router = AppRouter.create(
      initialLocation: AppPaths.admin,
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });

    await tester.pumpRouter(router, size: TfTestSizes.mobile);

    // Hamburger açar, Esc kapatır.
    await tester.tap(find.byTooltip(l10n.navOpenMenu));
    await tester.pumpAndSettle();
    expect(find.byType(AdminDrawer), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AdminDrawer), findsNothing);

    // Yeniden aç, Üyeler seç: çekmece kapanır ve rota değişir.
    await tester.tap(find.byTooltip(l10n.navOpenMenu));
    await tester.pumpAndSettle();
    expect(find.byType(AdminDrawer), findsOneWidget);

    final drawerMembers = find.descendant(
      of: find.byType(AdminDrawer),
      matching: find.text(l10n.adminNavMembers),
    );
    await tester.tap(drawerMembers);
    await tester.pumpAndSettle();

    expect(find.byType(AdminDrawer), findsNothing);
    expect(find.byType(AdminMembersView), findsOneWidget);
  });

  testWidgets(
    'Siteyi görüntüle kök sayfaya, Çıkış yap giriş sayfasına götürür',
    (
      tester,
    ) async {
      final fakeAuth = await setUpWithAuth();
      final session = ValueNotifier<SessionState>(_adminSessionState);
      final sub = fakeAuth.watchSession().listen((current) {
        session.value = current == null
            ? const SessionState()
            : SessionState(
                status: AuthStatus.signedIn,
                uid: current.uid,
                email: current.email,
                isAdmin: current.isAdmin,
              );
      });
      final router = AppRouter.create(
        initialLocation: AppPaths.admin,
        session: session,
      );
      addTearDown(() async {
        await sub.cancel();
        router.dispose();
        session.dispose();
      });

      await tester.pumpRouter(router);

      await tester.tap(find.text(l10n.adminNavViewSite));
      await tester.pumpAndSettle();
      expect(find.byType(LandingView), findsOneWidget);

      // Yeniden /admin'e gidip Çıkış yap'a bas.
      router.go(AppPaths.admin);
      await tester.pumpAndSettle();
      expect(find.byType(AdminDashboardView), findsOneWidget);

      await tester.tap(find.text(l10n.adminSignOut));
      await tester.pumpAndSettle();

      expect(fakeAuth.signOutCount, 1);
      expect(find.byType(AdminLoginView), findsOneWidget);
    },
  );

  testWidgets('oturum unknown iken kabuk yalnızca TfLoadingState çizer', (
    tester,
  ) async {
    await setUpWithAuth(emitInitial: false);
    final session = ValueNotifier<SessionState>(
      const SessionState(status: AuthStatus.unknown),
    );
    final router = AppRouter.create(
      initialLocation: AppPaths.admin,
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });

    await tester.pumpRouter(router, settle: false);
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(TfLoadingState), findsOneWidget);
    expect(find.byType(AdminSideNav), findsNothing);
    expect(find.byType(AdminTopBar), findsNothing);
    expect(find.byType(AdminDashboardView), findsNothing);
  });

  testWidgets('Tab ile menü öğesine ulaşılır ve Enter ile gidilir', (
    tester,
  ) async {
    await setUpWithAuth();
    final session = ValueNotifier<SessionState>(_adminSessionState);
    final router = AppRouter.create(
      initialLocation: AppPaths.admin,
      session: session,
    );
    addTearDown(() {
      router.dispose();
      session.dispose();
    });

    await tester.pumpRouter(router);

    final navMembers = find.descendant(
      of: find.byType(AdminSideNav),
      matching: find.text(l10n.adminNavMembers),
    );
    final membersButton = find.ancestor(
      of: navMembers,
      matching: find.byType(TextButton),
    );

    bool isMembersFocused() {
      final focusContext = FocusManager.instance.primaryFocus?.context;
      if (focusContext == null) return false;
      final target = tester.element(membersButton);
      if (focusContext == target) return true;
      var found = false;
      focusContext.visitAncestorElements((ancestor) {
        if (ancestor == target) {
          found = true;
          return false;
        }
        return true;
      });
      return found;
    }

    for (var i = 0; i < 20 && !isMembersFocused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(isMembersFocused(), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(AdminMembersView), findsOneWidget);
  });

  group('genişlikler ve uzun e-posta taşma denetimi', () {
    for (final size in TfTestSizes.all) {
      testWidgets('taşma yok: ${size.width.toInt()} px', (tester) async {
        await setUpWithAuth(
          initialSession: const AdminSession(
            uid: 'admin-long',
            email: _longEmail,
            isAdmin: true,
          ),
        );
        final session = ValueNotifier<SessionState>(_adminSessionState);
        final router = AppRouter.create(
          initialLocation: AppPaths.admin,
          session: session,
        );
        addTearDown(() {
          router.dispose();
          session.dispose();
        });

        await tester.pumpRouter(router, size: size);
        expect(tester.takeException(), isNull);

        // 1024 px altında e-posta yalnızca çekmecede çizilir: çekmeceyi aç.
        if (size.width < 1024) {
          await tester.tap(find.byTooltip(l10n.navOpenMenu));
          await tester.pumpAndSettle();
        }
        expect(find.text(_longEmail), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
