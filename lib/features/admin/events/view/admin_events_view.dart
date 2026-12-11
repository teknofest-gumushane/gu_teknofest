import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_events_state.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_events_view_model.dart';
import 'package:gu_teknofest/features/admin/events/view/mixin/admin_events_view_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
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

class AdminEventsView extends ConsumerStatefulWidget {
  const AdminEventsView({super.key});

  @override
  ConsumerState<AdminEventsView> createState() => _AdminEventsViewState();
}

class _AdminEventsViewState extends ConsumerState<AdminEventsView>
    with AdminEventsViewMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminEventsViewModelProvider);
    return AdminPageFrame(
      title: l10n.adminNavEvents,
      actions: [
        TfButton(
          label: l10n.adminEventsAdd,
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

  Widget _buildContent(AppLocalizations l10n, AdminEventsState state) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.adminEventsErrorMessage,
        onRetry: () => unawaited(onRetry()),
      );
    }
    if (state.isFetching || !state.hasFetched) return const TfLoadingState();
    if (state.events.isEmpty) {
      return state.showDeleted
          ? TfEmptyState(title: l10n.adminEventsDeletedEmptyTitle)
          : TfEmptyState(
              title: l10n.adminEventsEmptyTitle,
              actionLabel: l10n.adminEventsAdd,
              onAction: openCreate,
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < state.events.length; i++) ...[
          if (i > 0) TfGap.h12,
          _EventRow(
            event: state.events[i],
            isDeleted: state.showDeleted,
            isBusy: state.busyIds.contains(state.events[i].id),
            referenceTime: state.referenceTime ?? state.events[i].eventTime,
            onEdit: () => openEdit(state.events[i].id),
            onDelete: () => unawaited(confirmDelete(state.events[i])),
            onRestore: () => unawaited(restore(state.events[i])),
          ),
        ],
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    required this.event,
    required this.isDeleted,
    required this.isBusy,
    required this.referenceTime,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
  });

  final EventModel event;
  final bool isDeleted;
  final bool isBusy;
  final DateTime referenceTime;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TfListRow(
      title: event.name,
      subtitle: l10n.adminEventsRowDate(
        event.eventTime.trLongDate,
        event.eventTime.trTime,
      ),
      isMuted: isDeleted,
      badges: [
        TfTag(
          label: event.isUpcomingAt(referenceTime)
              ? l10n.adminEventsUpcomingBadge
              : l10n.adminEventsPastBadge,
        ),
        if (isDeleted) TfTag(label: l10n.commonDeletedBadge),
      ],
      actions: isDeleted
          ? [
              TfIconButton(
                icon: TfIcons.restore,
                label: l10n.commonRestoreSemantics(event.name),
                onPressed: isBusy ? null : onRestore,
              ),
            ]
          : [
              TfIconButton(
                icon: TfIcons.edit,
                label: l10n.commonEditSemantics(event.name),
                onPressed: isBusy ? null : onEdit,
              ),
              TfIconButton(
                icon: TfIcons.delete,
                label: l10n.commonDeleteSemantics(event.name),
                onPressed: isBusy ? null : onDelete,
              ),
            ],
    );
  }
}
