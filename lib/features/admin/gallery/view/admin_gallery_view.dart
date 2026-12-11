import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_state.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_view_model.dart';
import 'package:gu_teknofest/features/admin/gallery/view/mixin/admin_gallery_view_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_image_batch_progress.dart';
import 'package:gu_teknofest/product/widget/tf_list_row.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:tf_data/tf_data.dart';

/// Admin galeri listesi ekranı (`/admin/gallery`, #70).
class AdminGalleryView extends ConsumerStatefulWidget {
  /// Galeri listesi ekranını oluşturur.
  const AdminGalleryView({super.key});

  @override
  ConsumerState<AdminGalleryView> createState() => _AdminGalleryViewState();
}

class _AdminGalleryViewState extends ConsumerState<AdminGalleryView>
    with AdminGalleryViewMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminGalleryViewModelProvider);

    return AdminPageFrame(
      title: l10n.adminNavGallery,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildToolbar(context, l10n, state),
          if (state.uploads.isNotEmpty) ...[
            TfGap.h16,
            TfImageBatchProgress(
              entries: state.uploads,
              onClose: state.isUploading
                  ? null
                  : ref
                        .read(adminGalleryViewModelProvider.notifier)
                        .clearUploads,
            ),
          ],
          TfGap.h16,
          _buildContent(l10n, state),
        ],
      ),
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    AppLocalizations l10n,
    AdminGalleryState state,
  ) {
    final toggle = TfSwitch(
      label: l10n.commonShowDeleted,
      value: state.showDeleted,
      onChanged: (value) => unawaited(onShowDeletedChanged(value: value)),
    );
    if (state.showDeleted) return toggle;

    final add = TfButton(
      label: l10n.adminGalleryAdd,
      icon: TfIcons.addPhoto,
      isLoading: state.isUploading,
      onPressed: () => unawaited(addImages()),
    );
    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          toggle,
          TfGap.h8,
          Align(alignment: AlignmentDirectional.centerStart, child: add),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: toggle),
        TfGap.w16,
        add,
      ],
    );
  }

  Widget _buildContent(AppLocalizations l10n, AdminGalleryState state) {
    if (state.isError) {
      return TfErrorState(
        message: l10n.adminGalleryErrorMessage,
        onRetry: () => unawaited(onRetry()),
      );
    }
    if (state.isFetching || !state.hasFetched) {
      return const TfLoadingState();
    }
    if (state.items.isEmpty) {
      if (state.showDeleted) {
        return TfEmptyState(title: l10n.adminGalleryDeletedEmptyTitle);
      }
      return TfEmptyState(
        title: l10n.adminGalleryEmptyTitle,
        description: l10n.adminGalleryEmptyDescription,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < state.items.length; i++) ...[
          if (i > 0) TfGap.h12,
          _GalleryRow(
            item: state.items[i],
            isDeleted: state.showDeleted,
            isBusy: state.busyIds.contains(state.items[i].id),
            onEdit: () => openEdit(state.items[i].id),
            onDelete: () => unawaited(confirmDelete(state.items[i])),
            onRestore: () => unawaited(restore(state.items[i])),
          ),
        ],
      ],
    );
  }
}

class _GalleryRow extends StatelessWidget {
  const _GalleryRow({
    required this.item,
    required this.isDeleted,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
  });

  final GalleryItemModel item;
  final bool isDeleted;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trimmedTitle = item.title.trim();
    final displayTitle = trimmedTitle.isEmpty
        ? l10n.adminGalleryUntitled
        : trimmedTitle;
    final trimmedDescription = item.description?.trim();
    final subtitle =
        (trimmedDescription != null && trimmedDescription.isNotEmpty)
        ? trimmedDescription
        : null;

    return TfListRow(
      leading: SizedBox(
        width: TfSizes.adminThumbnail,
        child: TfNetworkImage(
          path: item.imagePath,
          placeholderLabel: displayTitle,
          aspectRatio: TfSizes.galleryAspectRatio,
          borderRadius: TfRadius.smAll,
        ),
      ),
      title: displayTitle,
      subtitle: subtitle,
      isMuted: isDeleted,
      badges: [
        TfTag(label: l10n.formDisplayOrderBadge(item.displayOrder)),
        if (isDeleted) TfTag(label: l10n.commonDeletedBadge),
      ],
      actions: isDeleted
          ? [
              TfIconButton(
                icon: TfIcons.restore,
                label: l10n.commonRestoreSemantics(displayTitle),
                onPressed: isBusy ? null : onRestore,
              ),
            ]
          : [
              TfIconButton(
                icon: TfIcons.edit,
                label: l10n.commonEditSemantics(displayTitle),
                onPressed: isBusy ? null : onEdit,
              ),
              TfIconButton(
                icon: TfIcons.delete,
                label: l10n.commonDeleteSemantics(displayTitle),
                onPressed: isBusy ? null : onDelete,
              ),
            ],
    );
  }
}
