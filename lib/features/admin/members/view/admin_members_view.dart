import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_state.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_view_model.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Admin üyeler listesi yer tutucu ekranı (`/admin/members`, #68).
class AdminMembersView extends ConsumerStatefulWidget {
  /// Yer tutucu ekranı oluşturur.
  const AdminMembersView({super.key});

  @override
  ConsumerState<AdminMembersView> createState() => _AdminMembersViewState();
}

class _AdminMembersViewState extends ConsumerState<AdminMembersView> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(
        () => ref.read(adminMembersViewModelProvider.notifier).fetch(),
      ),
    );
  }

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
          onPressed: () => const AdminMemberCreateRoute().go(context),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TfSwitch(
            label: l10n.commonShowDeleted,
            value: state.showDeleted,
            onChanged: (v) => unawaited(
              ref
                  .read(adminMembersViewModelProvider.notifier)
                  .setShowDeleted(v),
            ),
          ),
          TfGap.h16,
          _content(context, state),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, AdminMembersState state) {
    final l10n = context.l10n;
    if (state.isError) {
      return TfErrorState(
        message: l10n.adminMembersErrorMessage,
        onRetry: () =>
            unawaited(ref.read(adminMembersViewModelProvider.notifier).fetch()),
      );
    }
    if (state.isFetching || !state.hasFetched) {
      return const TfLoadingState();
    }
    if (state.members.isEmpty) {
      return TfEmptyState(
        title: state.showDeleted
            ? l10n.adminMembersDeletedEmptyTitle
            : l10n.adminMembersEmptyTitle,
        actionLabel: state.showDeleted ? null : l10n.adminMembersAdd,
        onAction: state.showDeleted
            ? null
            : () => const AdminMemberCreateRoute().go(context),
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
            onEdit: () =>
                AdminMemberEditRoute(id: state.members[i].id).go(context),
            onDelete: () => _delete(state.members[i]),
            onRestore: () => _restore(state.members[i]),
          ),
        ],
      ],
    );
  }

  Future<void> _delete(MemberModel member) async {
    final confirmed = await showTfConfirmDialog(
      context: context,
      title: context.l10n.commonDeleteConfirmTitle(member.name),
      message: context.l10n.commonDeleteConfirmBody,
      confirmLabel: context.l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final ok = await ref
        .read(adminMembersViewModelProvider.notifier)
        .softDelete(member.id);
    if (mounted) {
      showTfSnackBar(
        context,
        ok
            ? context.l10n.commonDeletedMessage
            : context.l10n.commonActionFailed,
        isError: !ok,
      );
    }
  }

  Future<void> _restore(MemberModel member) async {
    final ok = await ref
        .read(adminMembersViewModelProvider.notifier)
        .restore(member.id);
    if (mounted) {
      showTfSnackBar(
        context,
        ok
            ? context.l10n.commonRestoredMessage
            : context.l10n.commonActionFailed,
        isError: !ok,
      );
    }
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
