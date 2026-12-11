import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_state.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_view_model.dart';
import 'package:gu_teknofest/features/admin/gallery/view/mixin/admin_gallery_form_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Admin galeri öğesi düzenleme sayfası (`/admin/gallery/:id/edit`, #70).
class AdminGalleryItemFormView extends ConsumerStatefulWidget {
  /// Form sayfasını oluşturur.
  const AdminGalleryItemFormView({required this.id, super.key});

  /// Düzenlenen galeri öğesinin kimliği.
  final String id;

  @override
  ConsumerState<AdminGalleryItemFormView> createState() =>
      _AdminGalleryItemFormViewState();
}

class _AdminGalleryItemFormViewState
    extends ConsumerState<AdminGalleryItemFormView>
    with AdminGalleryFormMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminGalleryFormViewModelProvider);

    return AdminPageFrame(
      title: l10n.adminGalleryFormEditTitle,
      child: PopScope(
        canPop: !state.isSaving,
        child: _buildBody(context, l10n, state),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    AdminGalleryFormState state,
  ) {
    if (state.isLoadError) {
      return TfErrorState(
        message: l10n.commonLoadFailed,
        onRetry: () => unawaited(onRetryLoad()),
      );
    }
    if (state.isNotFound) {
      return TfEmptyState(
        title: l10n.commonRecordNotFound,
        actionLabel: l10n.commonBackToList,
        onAction: onCancel,
      );
    }
    final original = state.original;
    if (state.isLoading || !isInitialized || original == null) {
      return const TfLoadingState();
    }

    final enabled = !state.isSaving;
    final trimmedTitle = original.title.trim();
    final placeholderLabel = trimmedTitle.isEmpty
        ? l10n.adminGalleryUntitled
        : trimmedTitle;

    return TfFormScaffold(
      isSubmitting: state.isSaving,
      errorMessage: state.isError ? l10n.commonSaveFailed : null,
      onSubmit: () => unawaited(onSave()),
      onCancel: onCancel,
      children: [
        _GalleryPreview(
          imagePath: original.imagePath,
          placeholderLabel: placeholderLabel,
        ),
        TfTextField(
          label: l10n.adminGalleryFormTitle,
          controller: controllerOf(AdminGalleryField.title),
          focusNode: focusNodeOf(AdminGalleryField.title),
          errorText: state.errors[AdminGalleryField.title]?.message(l10n),
          textInputAction: TextInputAction.next,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminGalleryField.title),
        ),
        TfTextField(
          label: l10n.formDescription,
          controller: controllerOf(AdminGalleryField.description),
          focusNode: focusNodeOf(AdminGalleryField.description),
          errorText: state.errors[AdminGalleryField.description]?.message(l10n),
          maxLines: 4,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminGalleryField.description),
        ),
        TfTextField(
          label: l10n.formDisplayOrder,
          hint: l10n.formDisplayOrderHint,
          controller: controllerOf(AdminGalleryField.displayOrder),
          focusNode: focusNodeOf(AdminGalleryField.displayOrder),
          errorText: state.errors[AdminGalleryField.displayOrder]?.message(
            l10n,
          ),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminGalleryField.displayOrder),
        ),
      ],
    );
  }
}

class _GalleryPreview extends StatelessWidget {
  const _GalleryPreview({
    required this.imagePath,
    required this.placeholderLabel,
  });

  final String imagePath;
  final String placeholderLabel;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TfSizes.stateMaxWidth),
          child: TfNetworkImage(
            path: imagePath,
            placeholderLabel: placeholderLabel,
            aspectRatio: TfSizes.galleryAspectRatio,
            borderRadius: TfRadius.mdAll,
          ),
        ),
        TfGap.h8,
        Text(
          l10n.formImageUploadLater,
          style: tf.text.caption.copyWith(color: tf.colors.textMuted),
        ),
      ],
    );
  }
}
