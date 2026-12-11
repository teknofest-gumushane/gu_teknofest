import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_state.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_view_model.dart';
import 'package:gu_teknofest/features/admin/members/view/mixin/admin_members_view_mixin.dart';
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
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Admin üyeler listesi ekranı (`/admin/members`, #68).
class AdminMembersView extends ConsumerStatefulWidget {
  /// Üyeler listesi ekranını oluşturur.
  const AdminMembersView({super.key});

  @override
  ConsumerState<AdminMembersView> createState() => _AdminMembersViewState();
}

class _AdminMembersViewState extends ConsumerState<AdminMembersView>
    with AdminMembersViewMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminMembersViewModelProvider);
    return AdminPageFrame(
      title: l10n.adminNavMembers,
      actions: [
        TfButton(
          label: l10n.adminMembersAdd,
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

  Widget _buildContent(AppLocalizations l10n, AdminMembersState state) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.adminMembersErrorMessage,
        onRetry: () => unawaited(onRetry()),
      );
    }
    if (state.isFetching || !state.hasFetched) return const TfLoadingState();
    if (state.members.isEmpty) {
      return state.showDeleted
          ? TfEmptyState(title: l10n.adminMembersDeletedEmptyTitle)
          : TfEmptyState(
              title: l10n.adminMembersEmptyTitle,
              actionLabel: l10n.adminMembersAdd,
              onAction: openCreate,
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < state.members.length; i++) ...[
          if (i > 0) TfGap.h12,
          _MemberRow(
            member: state.members[i],
            isDeleted: state.showDeleted,
            busy: state.busyIds.contains(state.members[i].id),
            onEdit: () => openEdit(state.members[i].id),
            onDelete: () => unawaited(confirmDelete(state.members[i])),
            onRestore: () => unawaited(restore(state.members[i])),
          ),
        ],
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.isDeleted,
    required this.busy,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
  });
  final MemberModel member;
  final bool isDeleted;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TfListRow(
      title: member.name,
      subtitle: member.title.isEmpty ? null : member.title,
      isMuted: isDeleted,
      badges: [
        TfTag(label: l10n.formDisplayOrderBadge(member.displayOrder)),
        if (!member.isActive) TfTag(label: l10n.adminMembersInactiveBadge),
        if (isDeleted) TfTag(label: l10n.commonDeletedBadge),
      ],
      actions: isDeleted
          ? [
              TfIconButton(
                icon: TfIcons.restore,
                label: l10n.commonRestoreSemantics(member.name),
                onPressed: busy ? null : onRestore,
              ),
            ]
          : [
              TfIconButton(
                icon: TfIcons.edit,
                label: l10n.commonEditSemantics(member.name),
                onPressed: busy ? null : onEdit,
              ),
              TfIconButton(
                icon: TfIcons.delete,
                label: l10n.commonDeleteSemantics(member.name),
                onPressed: busy ? null : onDelete,
              ),
            ],
    );
  }
}
