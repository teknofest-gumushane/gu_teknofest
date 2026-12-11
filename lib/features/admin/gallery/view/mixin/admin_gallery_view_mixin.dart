import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_view_model.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_confirm_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:tf_data/tf_data.dart';

/// [AdminGalleryView]'in yaşam döngüsü, gezinme, toplu görsel ekleme, silme
/// onayı ve geri alma akışları.
mixin AdminGalleryViewMixin on ConsumerState<AdminGalleryView> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        if (!mounted) return;
        await ref.read(adminGalleryViewModelProvider.notifier).fetch();
      }),
    );
  }

  /// [id] kimlikli galeri kaydının düzenleme sayfasına gider.
  void openEdit(String id) => AdminGalleryItemEditRoute(id: id).go(context);

  /// Liste okumasını yeniden dener.
  Future<void> onRetry() =>
      ref.read(adminGalleryViewModelProvider.notifier).fetch();

  /// "Silinenleri göster" anahtarını değiştirir.
  Future<void> onShowDeletedChanged({required bool value}) =>
      ref.read(adminGalleryViewModelProvider.notifier).setShowDeleted(value);

  /// Görselleri seçtirip toplu ekler (view model) ve özet bildirimini
  /// gösterir; seçim kesildiyse bildirime sınır bilgisi de eklenir.
  Future<void> addImages() async {
    final summary = await ref
        .read(adminGalleryViewModelProvider.notifier)
        .addImages();
    if (summary == null || !mounted) return;
    final l10n = context.l10n;
    // Ardışık iki bildirim birbirini kapatır; iki ayrı cümle tek bildirimde
    // ayrı satırlarda gösterilir.
    final message = [
      l10n.imageBatchSummary(summary.done, summary.failed).trim(),
      if (summary.truncated)
        l10n.imageBatchTruncated(Limits.imageBatchMaxCount),
    ].join('\n');
    showTfSnackBar(context, message, isError: summary.failed > 0);
  }

  /// Onay penceresiyle [item] kaydını siler (soft delete) ve bildirim
  /// gösterir.
  Future<void> confirmDelete(GalleryItemModel item) async {
    final l10n = context.l10n;
    final trimmedTitle = item.title.trim();
    final title = trimmedTitle.isEmpty
        ? l10n.adminGalleryUntitled
        : trimmedTitle;

    final confirmed = await showTfConfirmDialog(
      context: context,
      title: l10n.commonDeleteConfirmTitle(title),
      message: l10n.commonDeleteConfirmBody,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final deleted = await ref
        .read(adminGalleryViewModelProvider.notifier)
        .softDelete(item.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      deleted ? l10n.commonDeletedMessage : l10n.commonActionFailed,
      isError: !deleted,
    );
  }

  /// Silinmiş [item] kaydını onay sormadan geri alır ve bildirim gösterir.
  Future<void> restore(GalleryItemModel item) async {
    final l10n = context.l10n;
    final restored = await ref
        .read(adminGalleryViewModelProvider.notifier)
        .restore(item.id);
    if (!mounted) return;
    showTfSnackBar(
      context,
      restored ? l10n.commonRestoredMessage : l10n.commonActionFailed,
      isError: !restored,
    );
  }
}
