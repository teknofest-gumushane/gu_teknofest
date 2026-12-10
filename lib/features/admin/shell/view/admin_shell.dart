import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/core/di/app_provider_mixin.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/admin/shell/admin_destination.dart';
import 'package:gu_teknofest/features/admin/shell/view/widget/admin_drawer.dart';
import 'package:gu_teknofest/features/admin/shell/view/widget/admin_side_nav.dart';
import 'package:gu_teknofest/features/admin/shell/view/widget/admin_top_bar.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';

/// Admin paneli kabuğu: ≥ 1024 px'te yan menü, altında üst bar + çekmece.
///
/// Oturum [AuthStatus.unknown] iken menü ve ekran çizilmeden yalnızca
/// [TfLoadingState] gösterilir.
class AdminShell extends ConsumerStatefulWidget {
  /// Admin kabuğunu oluşturur.
  const AdminShell({
    required this.location,
    required this.child,
    super.key,
  });

  /// Geçerli eşlenen rota adresi (`GoRouterState.matchedLocation`).
  final String location;

  /// `ShellRoute` içindeki aktif admin ekranı.
  final Widget child;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> with AppProviderMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _closeDrawerIfOpen() {
    final scaffold = _scaffoldKey.currentState;
    if (scaffold?.isEndDrawerOpen ?? false) {
      scaffold?.closeEndDrawer();
    }
  }

  void _handleSelect(AdminDestination destination) {
    _closeDrawerIfOpen();
    destination.go(context);
  }

  void _handleViewSite() {
    _closeDrawerIfOpen();
    const LandingRoute().go(context);
  }

  void _handleSignOut() {
    _closeDrawerIfOpen();
    unawaited(sessionNotifier.signOut());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tf.colors;

    if (session.status == AuthStatus.unknown) {
      return Scaffold(
        backgroundColor: colors.surface,
        body: const TfLoadingState(),
      );
    }

    final selected = AdminDestination.fromLocation(widget.location);

    if (context.isDesktop) {
      return Scaffold(
        backgroundColor: colors.surface,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminSideNav(
              selected: selected,
              email: session.email,
              onSelected: _handleSelect,
              onViewSite: _handleViewSite,
              onSignOut: _handleSignOut,
            ),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colors.surface,
      endDrawer: AdminDrawer(
        selected: selected,
        email: session.email,
        onSelected: _handleSelect,
        onViewSite: _handleViewSite,
        onSignOut: _handleSignOut,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminTopBar(
            onOpenMenu: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}
