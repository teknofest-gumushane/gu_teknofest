import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/core/di/app_provider_mixin.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';

/// Geçici yönetici panosu ekranı (`/admin`).
///
/// Gerçek kabuk ve pano #65 görevinde bunun yerini alır.
class AdminDashboardView extends ConsumerStatefulWidget {
  /// Geçici yönetici panosu ekranını oluşturur.
  const AdminDashboardView({super.key});

  @override
  ConsumerState<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends ConsumerState<AdminDashboardView>
    with AppProviderMixin {
  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    if (session.status == AuthStatus.unknown) {
      return Scaffold(
        backgroundColor: colors.surface,
        body: const TfLoadingState(),
      );
    }

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: context.pageGutter,
              vertical: TfSpacing.s32,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.adminPanelTitle,
                    textAlign: TextAlign.center,
                    style: tf.text.headline.copyWith(color: colors.deep),
                  ),
                ),
                TfGap.h24,
                const TfComingSoon(),
                TfGap.h24,
                TfButton(
                  label: l10n.adminSignOut,
                  onPressed: () => unawaited(sessionNotifier.signOut()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
