import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_applications_state.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_applications_view_model.dart';
import 'package:gu_teknofest/features/admin/applications/view/mixin/admin_applications_view_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:tf_data/tf_data.dart';

/// Admin başvurular listesi ekranı (`/admin/applications`, #72).
///
/// E-posta ve telefon listede gösterilmez; yalnızca ayrıntı sayfasında yer alır.
class AdminApplicationsView extends ConsumerStatefulWidget {
  /// Başvurular listesi ekranını oluşturur.
  const AdminApplicationsView({super.key});

  @override
  ConsumerState<AdminApplicationsView> createState() =>
      _AdminApplicationsViewState();
}

class _AdminApplicationsViewState extends ConsumerState<AdminApplicationsView>
    with AdminApplicationsViewMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminApplicationsViewModelProvider);

    return AdminPageFrame(
      title: l10n.adminNavApplications,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TfSwitch(
            label: l10n.commonShowDeleted,
            value: state.showDeleted,
            onChanged: (value) => unawaited(onShowDeletedChanged(value: value)),
          ),
          TfGap.h16,
          _buildContent(l10n, state),
        ],
      ),
    );
  }

  Widget _buildContent(AppLocalizations l10n, AdminApplicationsState state) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.adminApplicationsErrorMessage,
        onRetry: () => unawaited(onRetry()),
      );
    }
    if (state.isFetching || !state.hasFetched) {
      return const TfLoadingState();
    }
    if (state.applications.isEmpty) {
      return TfEmptyState(
        title: state.showDeleted
            ? l10n.adminApplicationsDeletedEmptyTitle
            : l10n.adminApplicationsEmptyTitle,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < state.applications.length; i++) ...[
          if (i > 0) TfGap.h12,
          _ApplicationRow(
            application: state.applications[i],
            isDeleted: state.showDeleted,
            isBusy: state.busyIds.contains(state.applications[i].id),
            onOpenDetail: () => openDetail(state.applications[i].id),
            onDelete: () => unawaited(confirmDelete(state.applications[i])),
            onRestore: () => unawaited(restore(state.applications[i])),
          ),
        ],
      ],
    );
  }
}

class _ApplicationRow extends StatelessWidget {
  const _ApplicationRow({
    required this.application,
    required this.isDeleted,
    required this.isBusy,
    required this.onOpenDetail,
    required this.onDelete,
    required this.onRestore,
  });

  final JoinApplicationModel application;
  final bool isDeleted;
  final bool isBusy;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fullName = l10n.adminApplicationFullName(
      application.firstName,
      application.lastName,
    );
    final createdAt = application.createdAt;

    return TfListRow(
      title: fullName,
      subtitle: l10n.adminApplicationMeta(
        application.classYear,
        application.department,
      ),
      isMuted: isDeleted,
      badges: [
        if (createdAt != null)
          TfTag(
            label: l10n.adminApplicationSubmittedAtValue(
              createdAt.trLongDate,
              createdAt.trTime,
            ),
          ),
        if (isDeleted) TfTag(label: l10n.commonDeletedBadge),
      ],
      actions: [
        TfIconButton(
          icon: TfIcons.visibility,
          label: l10n.adminApplicationViewSemantics(fullName),
          onPressed: isBusy ? null : onOpenDetail,
        ),
        if (isDeleted)
          TfIconButton(
            icon: TfIcons.restore,
            label: l10n.commonRestoreSemantics(fullName),
            onPressed: isBusy ? null : onRestore,
          )
        else
          TfIconButton(
            icon: TfIcons.delete,
            label: l10n.commonDeleteSemantics(fullName),
            onPressed: isBusy ? null : onDelete,
          ),
      ],
    );
  }
}
