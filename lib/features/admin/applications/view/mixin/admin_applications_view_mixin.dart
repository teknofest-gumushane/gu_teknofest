import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_applications_view_model.dart';
import 'package:gu_teknofest/features/admin/applications/view/admin_applications_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:tf_data/tf_data.dart';

/// [AdminApplicationsView]'in açılış okuması, ayrıntı geçişi, silme onayı ve
/// geri alma akışları.
mixin AdminApplicationsViewMixin on ConsumerState<AdminApplicationsView> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        if (!mounted) return;
        await ref.read(adminApplicationsViewModelProvider.notifier).fetch();
      }),
    );
  }

  /// [id] kimlikli başvurunun ayrıntı sayfasına gider (adreste yalnızca kimlik).
  void openDetail(String id) => AdminApplicationDetailRoute(id: id).go(context);

  /// Liste okumasını yeniden dener.
  Future<void> onRetry() =>
      ref.read(adminApplicationsViewModelProvider.notifier).fetch();

  /// "Silinenleri göster" anahtarını değiştirir.
  Future<void> onShowDeletedChanged({required bool value}) => ref
      .read(adminApplicationsViewModelProvider.notifier)
      .setShowDeleted(value);

  /// Onay penceresiyle [application] kaydını siler (soft delete) ve kişisel
  /// veri içermeyen kısa bildirim gösterir.
  Future<void> confirmDelete(JoinApplicationModel application) async {
    final l10n = context.l10n;
    final fullName = l10n.adminApplicationFullName(
      application.firstName,
      application.lastName,
    );
    final confirmed = await showTfConfirmDialog(
      context: context,
      title: l10n.commonDeleteConfirmTitle(fullName),
      message: l10n.commonDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final deleted = await ref
        .read(adminApplicationsViewModelProvider.notifier)
        .softDelete(application.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      deleted ? l10n.commonDeletedMessage : l10n.commonActionFailed,
      isError: !deleted,
    );
  }

  /// Silinmiş [application] kaydını onay sormadan geri alır ve bildirim
  /// gösterir.
  Future<void> restore(JoinApplicationModel application) async {
    final l10n = context.l10n;
    final restored = await ref
        .read(adminApplicationsViewModelProvider.notifier)
        .restore(application.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      restored ? l10n.commonRestoredMessage : l10n.commonActionFailed,
      isError: !restored,
    );
  }
}
