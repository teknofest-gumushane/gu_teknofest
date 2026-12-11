import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:gu_teknofest/features/landing/view/landing_view.dart';

part 'app_routes.g.dart';

/// Rota adresleri — tek yer.
abstract final class AppPaths {
  /// Genel sayfa.
  static const String landing = '/';

  /// Yönetici paneli (pano).
  static const String admin = '/admin';

  /// Yönetici giriş ekranı.
  static const String adminLogin = '/admin/login';

  /// Admin etkinlikler listesi.
  static const String adminEvents = '/admin/events';

  /// Admin yeni etkinlik formu.
  static const String adminEventsNew = '/admin/events/new';

  /// Admin üyeler listesi.
  static const String adminMembers = '/admin/members';

  /// Admin yeni üye formu.
  static const String adminMembersNew = '/admin/members/new';

  /// Admin projeler listesi.
  static const String adminProjects = '/admin/projects';

  /// Admin yeni proje formu.
  static const String adminProjectsNew = '/admin/projects/new';

  /// Admin galeri listesi.
  static const String adminGallery = '/admin/gallery';

  /// Admin başvurular listesi.
  static const String adminApplications = '/admin/applications';

  /// Admin ayarlar ekranı.
  static const String adminSettings = '/admin/settings';
}

/// Genel sayfa (`/`). Menü öğeleri rota değiştirmez; bölüme kaydırır.
@TypedGoRoute<LandingRoute>(path: AppPaths.landing)
final class LandingRoute extends GoRouteData with $LandingRoute {
  /// Rota oluşturur.
  const LandingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const LandingView();
}
