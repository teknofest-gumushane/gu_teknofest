import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/dashboard/provider/admin_dashboard_view_model.dart';
import 'package:gu_teknofest/features/admin/dashboard/view/widget/admin_stat_card.dart';
import 'package:gu_teknofest/features/admin/shell/admin_destination.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:intl/intl.dart';

/// Admin panosu ekranı (`/admin`): özet sayılar ve hızlı geçiş butonları.
class AdminDashboardView extends ConsumerStatefulWidget {
  /// Pano ekranını oluşturur.
  const AdminDashboardView({super.key});

  @override
  ConsumerState<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends ConsumerState<AdminDashboardView> {
  static final NumberFormat _numberFormat = NumberFormat.decimalPattern('tr');

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() {
        if (!mounted) return;
        unawaited(ref.read(adminDashboardViewModelProvider.notifier).fetch());
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final state = ref.watch(adminDashboardViewModelProvider);

    final Widget body;
    if (state.isError) {
      body = TfErrorState(
        message: l10n.adminDashboardErrorMessage,
        onRetry: () => unawaited(
          ref.read(adminDashboardViewModelProvider.notifier).fetch(),
        ),
      );
    } else if (state.isFetching || !state.hasFetched) {
      body = const TfLoadingState();
    } else {
      final applicationStatus = (state.isApplicationOpen ?? false)
          ? l10n.adminApplicationsOpen
          : l10n.adminApplicationsClosed;

      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TfResponsiveGrid(
            reveal: false,
            children: [
              AdminStatCard(
                label: l10n.adminDashboardUpcomingEvents,
                value: _numberFormat.format(state.upcomingEventCount),
              ),
              AdminStatCard(
                label: l10n.adminDashboardPastEvents,
                value: _numberFormat.format(state.pastEventCount),
              ),
              AdminStatCard(
                label: l10n.adminDashboardActiveMembers,
                value: _numberFormat.format(state.activeMemberCount),
              ),
              AdminStatCard(
                label: l10n.adminDashboardMembers,
                value: _numberFormat.format(state.memberCount),
              ),
              AdminStatCard(
                label: l10n.adminDashboardProjects,
                value: _numberFormat.format(state.projectCount),
              ),
              AdminStatCard(
                label: l10n.adminDashboardApplications,
                value: _numberFormat.format(state.applicationCount),
              ),
              AdminStatCard(
                label: l10n.adminDashboardApplicationStatus,
                value: applicationStatus,
              ),
            ],
          ),
          TfGap.h32,
          Semantics(
            header: true,
            child: Text(
              l10n.adminDashboardQuickActions,
              style: tf.text.title.copyWith(color: colors.deep),
            ),
          ),
          TfGap.h16,
          Wrap(
            spacing: TfSpacing.s12,
            runSpacing: TfSpacing.s12,
            children: [
              for (final destination in AdminDestination.quickActions)
                TfButton(
                  variant: TfButtonVariant.secondary,
                  icon: destination.icon,
                  label: destination.label(l10n),
                  onPressed: () => destination.go(context),
                ),
            ],
          ),
        ],
      );
    }

    return AdminPageFrame(
      title: l10n.adminNavDashboard,
      child: body,
    );
  }
}
