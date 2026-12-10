import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:gu_teknofest/features/admin/admin_views.dart'
    deferred as admin_views;
import 'package:gu_teknofest/features/auth/view/admin_login_view.dart'
    deferred as auth_view;
import 'package:gu_teknofest/product/navigation/deferred_route_view.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

part 'admin_routes.g.dart';

/// Yönetici giriş rotası (`/admin/login`).
///
/// Kabuğun dışında ve dosyada ilk sıradadır; gecikmeli yüklenir (D-04).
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

/// Admin paneli kabuk rotası: tüm `/admin` ekranlarını ortak menüyle sarar.
///
/// Bütün admin ekranları tek gecikmeli kütüphaneden (`admin_views`) gelir (D-04).
@TypedShellRoute<AdminShellRoute>(
  routes: [
    TypedGoRoute<AdminDashboardRoute>(
      path: AppPaths.admin,
      routes: [
        TypedGoRoute<AdminEventsRoute>(path: 'events'),
        TypedGoRoute<AdminEventCreateRoute>(path: 'events/new'),
        TypedGoRoute<AdminEventEditRoute>(path: 'events/:id/edit'),
        TypedGoRoute<AdminMembersRoute>(path: 'members'),
        TypedGoRoute<AdminMemberCreateRoute>(path: 'members/new'),
        TypedGoRoute<AdminMemberEditRoute>(path: 'members/:id/edit'),
        TypedGoRoute<AdminProjectsRoute>(path: 'projects'),
        TypedGoRoute<AdminProjectCreateRoute>(path: 'projects/new'),
        TypedGoRoute<AdminProjectEditRoute>(path: 'projects/:id/edit'),
        TypedGoRoute<AdminGalleryRoute>(path: 'gallery'),
        TypedGoRoute<AdminGalleryItemEditRoute>(path: 'gallery/:id/edit'),
        TypedGoRoute<AdminApplicationsRoute>(path: 'applications'),
        TypedGoRoute<AdminApplicationDetailRoute>(path: 'applications/:id'),
        TypedGoRoute<AdminSettingsRoute>(path: 'settings'),
      ],
    ),
  ],
)
final class AdminShellRoute extends ShellRouteData {
  /// Kabuk rotasını oluşturur.
  const AdminShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      DeferredRouteView(
        load: admin_views.loadLibrary,
        builder: (_) => admin_views.AdminShell(
          location: state.matchedLocation,
          child: navigator,
        ),
      );
}

/// Yönetici panosu rotası (`/admin`).
final class AdminDashboardRoute extends GoRouteData with $AdminDashboardRoute {
  /// Rota oluşturur.
  const AdminDashboardRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminDashboardView(),
  );
}

/// Admin etkinlikler listesi rotası (`/admin/events`).
final class AdminEventsRoute extends GoRouteData with $AdminEventsRoute {
  /// Rota oluşturur.
  const AdminEventsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminEventsView(),
  );
}

/// Admin yeni etkinlik rotası (`/admin/events/new`).
final class AdminEventCreateRoute extends GoRouteData
    with $AdminEventCreateRoute {
  /// Rota oluşturur.
  const AdminEventCreateRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminEventFormView(),
  );
}

/// Admin etkinlik düzenleme rotası (`/admin/events/:id/edit`).
final class AdminEventEditRoute extends GoRouteData with $AdminEventEditRoute {
  /// Rota oluşturur.
  const AdminEventEditRoute({required this.id});

  /// Düzenlenecek etkinliğin kimliği.
  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminEventFormView(id: id),
  );
}

/// Admin üyeler listesi rotası (`/admin/members`).
final class AdminMembersRoute extends GoRouteData with $AdminMembersRoute {
  /// Rota oluşturur.
  const AdminMembersRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminMembersView(),
  );
}

/// Admin yeni üye rotası (`/admin/members/new`).
final class AdminMemberCreateRoute extends GoRouteData
    with $AdminMemberCreateRoute {
  /// Rota oluşturur.
  const AdminMemberCreateRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminMemberFormView(),
  );
}

/// Admin üye düzenleme rotası (`/admin/members/:id/edit`).
final class AdminMemberEditRoute extends GoRouteData
    with $AdminMemberEditRoute {
  /// Rota oluşturur.
  const AdminMemberEditRoute({required this.id});

  /// Düzenlenecek üyenin kimliği.
  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminMemberFormView(id: id),
  );
}

/// Admin projeler listesi rotası (`/admin/projects`).
final class AdminProjectsRoute extends GoRouteData with $AdminProjectsRoute {
  /// Rota oluşturur.
  const AdminProjectsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminProjectsView(),
  );
}

/// Admin yeni proje rotası (`/admin/projects/new`).
final class AdminProjectCreateRoute extends GoRouteData
    with $AdminProjectCreateRoute {
  /// Rota oluşturur.
  const AdminProjectCreateRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminProjectFormView(),
  );
}

/// Admin proje düzenleme rotası (`/admin/projects/:id/edit`).
final class AdminProjectEditRoute extends GoRouteData
    with $AdminProjectEditRoute {
  /// Rota oluşturur.
  const AdminProjectEditRoute({required this.id});

  /// Düzenlenecek projenin kimliği.
  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminProjectFormView(id: id),
  );
}

/// Admin galeri listesi rotası (`/admin/gallery`).
final class AdminGalleryRoute extends GoRouteData with $AdminGalleryRoute {
  /// Rota oluşturur.
  const AdminGalleryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminGalleryView(),
  );
}

/// Admin galeri öğesi düzenleme rotası (`/admin/gallery/:id/edit`).
final class AdminGalleryItemEditRoute extends GoRouteData
    with $AdminGalleryItemEditRoute {
  /// Rota oluşturur.
  const AdminGalleryItemEditRoute({required this.id});

  /// Düzenlenecek galeri öğesinin kimliği.
  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminGalleryItemFormView(id: id),
  );
}

/// Admin başvurular listesi rotası (`/admin/applications`).
final class AdminApplicationsRoute extends GoRouteData
    with $AdminApplicationsRoute {
  /// Rota oluşturur.
  const AdminApplicationsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminApplicationsView(),
  );
}

/// Admin başvuru ayrıntı rotası (`/admin/applications/:id`).
final class AdminApplicationDetailRoute extends GoRouteData
    with $AdminApplicationDetailRoute {
  /// Rota oluşturur.
  const AdminApplicationDetailRoute({required this.id});

  /// Görüntülenecek başvurunun kimliği.
  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminApplicationDetailView(id: id),
  );
}

/// Admin ayarlar rotası (`/admin/settings`).
final class AdminSettingsRoute extends GoRouteData with $AdminSettingsRoute {
  /// Rota oluşturur.
  const AdminSettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => DeferredRouteView(
    load: admin_views.loadLibrary,
    builder: (_) => admin_views.AdminSettingsView(),
  );
}

/// Testlerde Dart VM'nin gecikmeli kütüphane yükleyicisinin `FakeAsync`
/// bölgesine kilitlenmemesi için admin rotalarını önceden yükler.
@visibleForTesting
Future<void> preloadAdminRoutes() async {
  await auth_view.loadLibrary();
  await admin_views.loadLibrary();
}
