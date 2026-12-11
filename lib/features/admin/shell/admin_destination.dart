import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

/// Admin paneli yan menü ve çekmece hedefleri.
enum AdminDestination {
  /// Pano (`/admin`).
  dashboard,

  /// Etkinlikler (`/admin/events`).
  events,

  /// Üyeler (`/admin/members`).
  members,

  /// Projeler (`/admin/projects`).
  projects,

  /// Galeri (`/admin/gallery`).
  gallery,

  /// Başvurular (`/admin/applications`).
  applications,

  /// Ayarlar (`/admin/settings`).
  settings;

  /// Hızlı işlem butonlarında gösterilen alt ekranlar (pano hariç).
  static const List<AdminDestination> quickActions = [
    events,
    members,
    projects,
    gallery,
    applications,
    settings,
  ];

  /// Hedefin kök adresi.
  String get path => switch (this) {
    AdminDestination.dashboard => AppPaths.admin,
    AdminDestination.events => AppPaths.adminEvents,
    AdminDestination.members => AppPaths.adminMembers,
    AdminDestination.projects => AppPaths.adminProjects,
    AdminDestination.gallery => AppPaths.adminGallery,
    AdminDestination.applications => AppPaths.adminApplications,
    AdminDestination.settings => AppPaths.adminSettings,
  };

  /// Menü öğesinin ikonu.
  TfIconData get icon => switch (this) {
    AdminDestination.dashboard => TfIcons.dashboard,
    AdminDestination.events => TfIcons.event,
    AdminDestination.members => TfIcons.group,
    AdminDestination.projects => TfIcons.rocket,
    AdminDestination.gallery => TfIcons.photoLibrary,
    AdminDestination.applications => TfIcons.assignment,
    AdminDestination.settings => TfIcons.settings,
  };

  /// Menü öğesinin yerelleştirilmiş etiketi.
  String label(AppLocalizations l10n) => switch (this) {
    AdminDestination.dashboard => l10n.adminNavDashboard,
    AdminDestination.events => l10n.adminNavEvents,
    AdminDestination.members => l10n.adminNavMembers,
    AdminDestination.projects => l10n.adminNavProjects,
    AdminDestination.gallery => l10n.adminNavGallery,
    AdminDestination.applications => l10n.adminNavApplications,
    AdminDestination.settings => l10n.adminNavSettings,
  };

  /// İlgili typed rotaya gider.
  void go(BuildContext context) {
    switch (this) {
      case AdminDestination.dashboard:
        const AdminDashboardRoute().go(context);
      case AdminDestination.events:
        const AdminEventsRoute().go(context);
      case AdminDestination.members:
        const AdminMembersRoute().go(context);
      case AdminDestination.projects:
        const AdminProjectsRoute().go(context);
      case AdminDestination.gallery:
        const AdminGalleryRoute().go(context);
      case AdminDestination.applications:
        const AdminApplicationsRoute().go(context);
      case AdminDestination.settings:
        const AdminSettingsRoute().go(context);
    }
  }

  /// Verilen [location] adresine karşılık gelen hedefi döner.
  ///
  /// `/admin` yalnızca tam eşleşmede [dashboard] döner; diğerleri kendi
  /// adres önekiyle (ör. `/admin/events/new` → [events]) eşlenir.
  static AdminDestination? fromLocation(String location) {
    if (location == AppPaths.admin) return AdminDestination.dashboard;
    for (final destination in AdminDestination.values) {
      if (destination == AdminDestination.dashboard) continue;
      final prefix = destination.path;
      if (location == prefix || location.startsWith('$prefix/')) {
        return destination;
      }
    }
    return null;
  }
}
