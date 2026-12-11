import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_projects_view_model.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_projects_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:tf_data/tf_data.dart';

/// [AdminProjectsView]'in yaşam döngüsü, gezinme, silme onayı ve geri alma
/// akışları.
mixin AdminProjectsViewMixin on ConsumerState<AdminProjectsView> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        if (!mounted) return;
        await ref.read(adminProjectsViewModelProvider.notifier).fetch();
      }),
    );
  }

  /// Yeni proje ekleme sayfasına gider.
  void openCreate() => const AdminProjectCreateRoute().go(context);

  /// [id] kimlikli projenin düzenleme sayfasına gider.
  void openEdit(String id) => AdminProjectEditRoute(id: id).go(context);

  /// Liste okumasını yeniden dener.
  Future<void> onRetry() =>
      ref.read(adminProjectsViewModelProvider.notifier).fetch();

  /// "Silinenleri göster" anahtarını değiştirir.
  Future<void> onShowDeletedChanged({required bool value}) =>
      ref.read(adminProjectsViewModelProvider.notifier).setShowDeleted(value);

  /// Onay penceresiyle [project] kaydını siler (soft delete) ve bildirim
  /// gösterir.
  Future<void> confirmDelete(ProjectModel project) async {
    final l10n = context.l10n;
    final confirmed = await showTfConfirmDialog(
      context: context,
      title: l10n.commonDeleteConfirmTitle(project.name),
      message: l10n.commonDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final deleted = await ref
        .read(adminProjectsViewModelProvider.notifier)
        .softDelete(project.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      deleted ? l10n.commonDeletedMessage : l10n.commonActionFailed,
      isError: !deleted,
    );
  }

  /// Silinmiş [project] kaydını onay sormadan geri alır ve bildirim gösterir.
  Future<void> restore(ProjectModel project) async {
    final l10n = context.l10n;
    final restored = await ref
        .read(adminProjectsViewModelProvider.notifier)
        .restore(project.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      restored ? l10n.commonRestoredMessage : l10n.commonActionFailed,
      isError: !restored,
    );
  }
}
