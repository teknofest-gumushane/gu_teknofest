import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_projects_state.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_projects_view_model.dart';
import 'package:gu_teknofest/features/admin/projects/view/mixin/admin_projects_view_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:tf_data/tf_data.dart';

/// Admin projeler listesi ekranı (`/admin/projects`, #69).
class AdminProjectsView extends ConsumerStatefulWidget {
  /// Projeler listesi ekranını oluşturur.
  const AdminProjectsView({super.key});

  @override
  ConsumerState<AdminProjectsView> createState() => _AdminProjectsViewState();
}

class _AdminProjectsViewState extends ConsumerState<AdminProjectsView>
    with AdminProjectsViewMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminProjectsViewModelProvider);

    return AdminPageFrame(
      title: l10n.adminNavProjects,
      actions: [
        TfButton(
          label: l10n.adminProjectsAdd,
          icon: TfIcons.add,
          onPressed: openCreate,
        ),
      ],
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

  Widget _buildContent(AppLocalizations l10n, AdminProjectsState state) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.adminProjectsErrorMessage,
        onRetry: () => unawaited(onRetry()),
      );
    }
    if (state.isFetching || !state.hasFetched) {
      return const TfLoadingState();
    }
    if (state.projects.isEmpty) {
      if (state.showDeleted) {
        return TfEmptyState(title: l10n.adminProjectsDeletedEmptyTitle);
      }
      return TfEmptyState(
        title: l10n.adminProjectsEmptyTitle,
        actionLabel: l10n.adminProjectsAdd,
        onAction: openCreate,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < state.projects.length; i++) ...[
          if (i > 0) TfGap.h12,
          _ProjectRow(
            project: state.projects[i],
            isDeleted: state.showDeleted,
            isBusy: state.busyIds.contains(state.projects[i].id),
            onEdit: () => openEdit(state.projects[i].id),
            onDelete: () => unawaited(confirmDelete(state.projects[i])),
            onRestore: () => unawaited(restore(state.projects[i])),
          ),
        ],
      ],
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({
    required this.project,
    required this.isDeleted,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
  });

  final ProjectModel project;
  final bool isDeleted;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trimmedDescription = project.description.trim();
    final statusLabel = switch (project.status) {
      ProjectStatus.active => l10n.adminProjectStatusActive,
      ProjectStatus.completed => l10n.adminProjectStatusCompleted,
    };

    return TfListRow(
      title: project.name,
      subtitle: trimmedDescription.isEmpty ? null : trimmedDescription,
      isMuted: isDeleted,
      badges: [
        TfTag(label: statusLabel),
        TfTag(label: l10n.formDisplayOrderBadge(project.displayOrder)),
        for (final tag in project.tags) TfTag(label: tag),
        if (isDeleted) TfTag(label: l10n.commonDeletedBadge),
      ],
      actions: isDeleted
          ? [
              TfIconButton(
                icon: TfIcons.restore,
                label: l10n.commonRestoreSemantics(project.name),
                onPressed: isBusy ? null : onRestore,
              ),
            ]
          : [
              TfIconButton(
                icon: TfIcons.edit,
                label: l10n.commonEditSemantics(project.name),
                onPressed: isBusy ? null : onEdit,
              ),
              TfIconButton(
                icon: TfIcons.delete,
                label: l10n.commonDeleteSemantics(project.name),
                onPressed: isBusy ? null : onDelete,
              ),
            ],
    );
  }
}
