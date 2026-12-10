import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/product/navigation/admin_redirect.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

void main() {
  const unknown = SessionState(status: AuthStatus.unknown);
  const signedOut = SessionState();
  const nonAdmin = SessionState(
    status: AuthStatus.signedIn,
    uid: 'u1',
    email: 'uye@ornek.test',
  );
  const admin = SessionState(
    status: AuthStatus.signedIn,
    uid: 'a1',
    email: 'yonetici@ornek.test',
    isAdmin: true,
  );

  group('AdminRedirect.resolve', () {
    const cases = <(String, String, SessionState, String?)>[
      // Genel rotalara dokunulmaz.
      ('/', 'unknown', unknown, null),
      ('/', 'signedOut', signedOut, null),
      ('/', 'nonAdmin', nonAdmin, null),
      ('/', 'admin', admin, null),
      ('/admin-other', 'signedOut', signedOut, null),
      ('/admin-other', 'admin', admin, null),

      // /admin
      (AppPaths.admin, 'unknown', unknown, null),
      (AppPaths.admin, 'signedOut', signedOut, AppPaths.adminLogin),
      (AppPaths.admin, 'nonAdmin', nonAdmin, AppPaths.adminLogin),
      (AppPaths.admin, 'admin', admin, null),

      // /admin alt rotaları
      ('/admin/events', 'unknown', unknown, null),
      ('/admin/events', 'signedOut', signedOut, AppPaths.adminLogin),
      ('/admin/events', 'nonAdmin', nonAdmin, AppPaths.adminLogin),
      ('/admin/events', 'admin', admin, null),

      // /admin/login
      (AppPaths.adminLogin, 'unknown', unknown, null),
      (AppPaths.adminLogin, 'signedOut', signedOut, null),
      (AppPaths.adminLogin, 'nonAdmin', nonAdmin, null),
      (AppPaths.adminLogin, 'admin', admin, AppPaths.admin),
    ];

    for (final (location, label, session, expected) in cases) {
      test('$location ($label) → $expected', () {
        expect(
          AdminRedirect.resolve(location: location, session: session),
          expected,
        );
      });
    }
  });
}
