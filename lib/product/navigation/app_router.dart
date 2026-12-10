import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/product/navigation/admin_redirect.dart';
import 'package:gu_teknofest/product/navigation/not_found_view.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart'
    as admin_routes;
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';

/// Yönlendirici. Rotalar `routes/` altında tanımlanır; yeni rota dosyası
/// eklenince [routes] listesine onun `$appRoutes`'u eklenir.
abstract final class AppRouter {
  /// Tüm rotalar.
  static List<RouteBase> get routes => <RouteBase>[
    ...admin_routes.$appRoutes,
    ...$appRoutes,
  ];

  /// Yönlendiriciyi kurar. [initialLocation] ve [session] testler içindir;
  /// [session] verilmezse oturum `signedOut` kabul edilir.
  static GoRouter create({
    String initialLocation = AppPaths.landing,
    ValueListenable<SessionState>? session,
  }) => GoRouter(
    initialLocation: initialLocation,
    routes: routes,
    refreshListenable: session,
    redirect: (_, state) => AdminRedirect.resolve(
      location: state.uri.path,
      session: session?.value ?? const SessionState(),
    ),
    errorBuilder: (context, state) => const NotFoundView(),
    debugLogDiagnostics: kDebugMode,
  );
}
