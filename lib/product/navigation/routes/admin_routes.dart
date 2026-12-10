import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:gu_teknofest/features/admin/dashboard/view/admin_dashboard_view.dart'
    deferred as admin_dashboard;
import 'package:gu_teknofest/features/auth/view/admin_login_view.dart'
    deferred as auth_view;
import 'package:gu_teknofest/product/navigation/deferred_route_view.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

part 'admin_routes.g.dart';

/// Yönetici giriş rotası (`/admin/login`).
///
/// Gecikmeli yüklenir (D-04); genel sayfa ziyaretçisi giriş kodunu indirmez.
@TypedGoRoute<AdminLoginRoute>(path: AppPaths.adminLogin)
final class AdminLoginRoute extends GoRouteData with $AdminLoginRoute {
  /// Rota oluşturur.
  const AdminLoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: auth_view.loadLibrary,
    builder: (_) => auth_view.AdminLoginView(),
  );
}

/// Yönetici panosu rotası (`/admin`).
///
/// Gecikmeli yüklenir (D-04); genel sayfa ziyaretçisi admin kodunu indirmez.
@TypedGoRoute<AdminDashboardRoute>(path: AppPaths.admin)
final class AdminDashboardRoute extends GoRouteData with $AdminDashboardRoute {
  /// Rota oluşturur.
  const AdminDashboardRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_dashboard.loadLibrary,
    builder: (_) => admin_dashboard.AdminDashboardView(),
  );
}

/// Testlerde Dart VM'nin gecikmeli kütüphane yükleyicisinin `FakeAsync`
/// bölgesine kilitlenmemesi için admin rotalarını önceden yükler.
@visibleForTesting
Future<void> preloadAdminRoutes() async {
  await auth_view.loadLibrary();
  await admin_dashboard.loadLibrary();
}
