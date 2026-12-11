import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_state.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_view_model.dart';
import 'package:gu_teknofest/features/admin/projects/view/mixin/admin_project_form_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_tag.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Admin proje ekleme / düzenleme sayfası (`/admin/projects/new` ve
/// `/admin/projects/:id/edit`, #69).
class AdminProjectFormView extends ConsumerStatefulWidget {
  /// Form sayfasını oluşturur; [id] `null` ise ekleme, doluysa düzenleme.
  const AdminProjectFormView({this.id, super.key});

  /// Düzenlenen projenin kimliği; eklemede `null`.
  final String? id;

  @override
  ConsumerState<AdminProjectFormView> createState() =>
      _AdminProjectFormViewState();
}

class _AdminProjectFormViewState extends ConsumerState<AdminProjectFormView>
    with AdminProjectFormMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminProjectFormViewModelProvider);
    final title = widget.id == null
        ? l10n.adminProjectFormCreateTitle
        : l10n.adminProjectFormEditTitle;

    return AdminPageFrame(
      title: title,
      child: PopScope(
        canPop: !state.isSaving,
        child: _buildBody(context, l10n, state),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    AdminProjectFormState state,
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
    if (state.isLoading || !isInitialized) {
      return const TfLoadingState();
    }

    final enabled = !state.isSaving;
    final imagePath = state.original?.imagePath?.trim();
    final hasImage = imagePath != null && imagePath.isNotEmpty;

    return TfFormScaffold(
      isSubmitting: state.isSaving,
      errorMessage: state.isError ? l10n.commonSaveFailed : null,
      onSubmit: () => unawaited(onSave()),
      onCancel: onCancel,
      children: [
        _ImagePreviewNote(
          imagePath: hasImage ? imagePath : null,
          placeholderLabel: state.original?.name ?? '',
        ),
        TfTextField(
          label: l10n.adminProjectFormName,
          controller: controllerOf(AdminProjectField.name),
          focusNode: focusNodeOf(AdminProjectField.name),
          errorText: state.errors[AdminProjectField.name]?.message(l10n),
          textInputAction: TextInputAction.next,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminProjectField.name),
        ),
        TfTextField(
          label: l10n.formDescription,
          controller: controllerOf(AdminProjectField.description),
          focusNode: focusNodeOf(AdminProjectField.description),
          errorText: state.errors[AdminProjectField.description]?.message(l10n),
          maxLines: 4,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminProjectField.description),
        ),
        _TagsField(
          controller: controllerOf(AdminProjectField.tags),
          focusNode: focusNodeOf(AdminProjectField.tags),
          errorText: state.errors[AdminProjectField.tags]?.message(l10n),
          tags: state.tags,
          enabled: enabled,
          onChanged: () => onFieldChanged(AdminProjectField.tags),
          onAdd: onAddTag,
          onRemove: onRemoveTag,
        ),
        _StatusField(
          status: state.status,
          enabled: enabled,
          onSelected: onStatusSelected,
        ),
        TfTextField(
          label: l10n.formDisplayOrder,
          hint: l10n.formDisplayOrderHint,
          controller: controllerOf(AdminProjectField.displayOrder),
          focusNode: focusNodeOf(AdminProjectField.displayOrder),
          errorText: state.errors[AdminProjectField.displayOrder]?.message(
            l10n,
          ),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminProjectField.displayOrder),
        ),
      ],
    );
  }
}

class _ImagePreviewNote extends StatelessWidget {
  const _ImagePreviewNote({
    required this.imagePath,
    required this.placeholderLabel,
  });

  final String? imagePath;
  final String placeholderLabel;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final l10n = context.l10n;
    final path = imagePath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (path != null) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: TfSizes.stateMaxWidth),
            child: TfNetworkImage(
              path: path,
              placeholderLabel: placeholderLabel,
              aspectRatio: TfSizes.galleryAspectRatio,
              borderRadius: TfRadius.mdAll,
            ),
          ),
          TfGap.h8,
        ],
        Text(
          l10n.formImageUploadLater,
          style: tf.text.bodySmall.copyWith(color: tf.colors.textMuted),
        ),
      ],
    );
  }
}

class _TagsField extends StatelessWidget {
  const _TagsField({
    required this.controller,
    required this.focusNode,
    required this.errorText,
    required this.tags,
    required this.enabled,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? errorText;
  final List<String> tags;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    final input = TfTextField(
      label: l10n.adminProjectFormTags,
      hideLabel: true,
      hint: l10n.adminProjectFormTagsHint,
      controller: controller,
      focusNode: focusNode,
      errorText: errorText,
      enabled: enabled,
      textInputAction: TextInputAction.done,
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onAdd(),
    );

    final addButton = TfButton(
      label: l10n.adminProjectFormAddTag,
      variant: TfButtonVariant.secondary,
      onPressed: enabled ? onAdd : null,
      expand: context.isMobile,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            l10n.adminProjectFormTags,
            style: tf.text.label.copyWith(
              color: enabled ? colors.deep : colors.textSubtle,
            ),
          ),
        ),
        TfGap.h8,
        if (context.isMobile) ...[
          input,
          TfGap.h8,
          addButton,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: input),
              TfGap.w12,
              addButton,
            ],
          ),
        if (tags.isNotEmpty) ...[
          TfGap.h12,
          Wrap(
            spacing: TfSpacing.s8,
            runSpacing: TfSpacing.s8,
            children: [
              for (final tag in tags)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: TfTag(label: tag)),
                    TfIconButton(
                      icon: TfIcons.close,
                      label: l10n.adminProjectFormRemoveTag(tag),
                      onPressed: enabled ? () => onRemove(tag) : null,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _StatusField extends StatelessWidget {
  const _StatusField({
    required this.status,
    required this.enabled,
    required this.onSelected,
  });

  final ProjectStatus status;
  final bool enabled;
  final ValueChanged<ProjectStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.adminProjectFormStatus,
          style: tf.text.label.copyWith(
            color: enabled ? colors.deep : colors.textSubtle,
          ),
        ),
        TfGap.h8,
        Wrap(
          spacing: TfSpacing.s8,
          runSpacing: TfSpacing.s8,
          children: [
            TfTag(
              label: l10n.adminProjectStatusActive,
              selected: status == ProjectStatus.active,
              onSelected: enabled
                  ? () => onSelected(ProjectStatus.active)
                  : null,
            ),
            TfTag(
              label: l10n.adminProjectStatusCompleted,
              selected: status == ProjectStatus.completed,
              onSelected: enabled
                  ? () => onSelected(ProjectStatus.completed)
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
