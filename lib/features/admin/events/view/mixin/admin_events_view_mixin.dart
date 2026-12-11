import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_events_view_model.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_events_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:tf_data/tf_data.dart';

mixin AdminEventsViewMixin on ConsumerState<AdminEventsView> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        if (mounted) {
          await ref.read(adminEventsViewModelProvider.notifier).fetch();
        }
      }),
    );
  }

  void openCreate() => const AdminEventCreateRoute().go(context);

  void openEdit(String id) => AdminEventEditRoute(id: id).go(context);

  Future<void> onRetry() =>
      ref.read(adminEventsViewModelProvider.notifier).fetch();

  Future<void> onShowDeletedChanged({required bool value}) =>
      ref.read(adminEventsViewModelProvider.notifier).setShowDeleted(value);

  Future<void> confirmDelete(EventModel event) async {
    final l10n = context.l10n;
    final confirmed = await showTfConfirmDialog(
      context: context,
      title: l10n.commonDeleteConfirmTitle(event.name),
      message: l10n.commonDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    final result = await ref
        .read(adminEventsViewModelProvider.notifier)
        .softDelete(event.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      result ? l10n.commonDeletedMessage : l10n.commonActionFailed,
      isError: !result,
    );
  }

  Future<void> restore(EventModel event) async {
    final result = await ref
        .read(adminEventsViewModelProvider.notifier)
        .restore(event.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      result
          ? context.l10n.commonRestoredMessage
          : context.l10n.commonActionFailed,
      isError: !result,
    );
  }
}
