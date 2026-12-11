import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/shell/admin_destination.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

void main() {
  group('AdminDestination.fromLocation', () {
    const cases = <(String, AdminDestination?)>[
      (AppPaths.admin, AdminDestination.dashboard),
      (AppPaths.adminEvents, AdminDestination.events),
      (AppPaths.adminEventsNew, AdminDestination.events),
      ('/admin/events/x/edit', AdminDestination.events),
      (AppPaths.adminMembers, AdminDestination.members),
      (AppPaths.adminMembersNew, AdminDestination.members),
      ('/admin/members/x/edit', AdminDestination.members),
      (AppPaths.adminProjects, AdminDestination.projects),
      (AppPaths.adminProjectsNew, AdminDestination.projects),
      ('/admin/projects/x/edit', AdminDestination.projects),
      (AppPaths.adminGallery, AdminDestination.gallery),
      ('/admin/gallery/x/edit', AdminDestination.gallery),
      (AppPaths.adminApplications, AdminDestination.applications),
      ('/admin/applications/x', AdminDestination.applications),
      (AppPaths.adminSettings, AdminDestination.settings),
      (AppPaths.landing, null),
      (AppPaths.adminLogin, null),
      ('/admin/events-other', null),
    ];

    for (final (location, expected) in cases) {
      test('$location → $expected', () {
        expect(AdminDestination.fromLocation(location), expected);
      });
    }
  });

  test('her hedefin path değeri AppPaths sabitleriyle aynıdır', () {
    expect(AdminDestination.dashboard.path, AppPaths.admin);
    expect(AdminDestination.events.path, AppPaths.adminEvents);
    expect(AdminDestination.members.path, AppPaths.adminMembers);
    expect(AdminDestination.projects.path, AppPaths.adminProjects);
    expect(AdminDestination.gallery.path, AppPaths.adminGallery);
    expect(AdminDestination.applications.path, AppPaths.adminApplications);
    expect(AdminDestination.settings.path, AppPaths.adminSettings);
  });
}
