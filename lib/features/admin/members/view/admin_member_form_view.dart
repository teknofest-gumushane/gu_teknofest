import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_state.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_view_model.dart';
import 'package:gu_teknofest/features/admin/members/view/mixin/admin_member_form_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/image/image_upload_view_model.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_checkbox.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:gu_teknofest/product/widget/tf_image_upload_field.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Admin üye ekleme / düzenleme sayfası (`/admin/members/new` ve
/// `/admin/members/:id/edit`, #68).
class AdminMemberFormView extends ConsumerStatefulWidget {
  /// Form sayfasını oluşturur; [id] `null` ise ekleme, doluysa düzenleme.
  const AdminMemberFormView({this.id, super.key});

  /// Düzenlenen üyenin kimliği; eklemede `null`.
  final String? id;

  @override
  ConsumerState<AdminMemberFormView> createState() =>
      _AdminMemberFormViewState();
}

class _AdminMemberFormViewState extends ConsumerState<AdminMemberFormView>
    with AdminMemberFormMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminMemberFormViewModelProvider);
    return AdminPageFrame(
      title: widget.id == null
          ? l10n.adminMemberFormCreateTitle
          : l10n.adminMemberFormEditTitle,
      child: PopScope(canPop: !state.isSaving, child: _body(context, state)),
    );
  }

  Widget _body(BuildContext context, AdminMemberFormState state) {
    final l10n = context.l10n;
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
    final tf = context.tf;
    final enabled = !state.isSaving;
    final owner = ImageOwner.member(state.draftId);
    final isImageBusy = ref.watch(
      imageUploadViewModelProvider(owner).select((s) => s.isBusy),
    );
    return TfFormScaffold(
      isSubmitting: state.isSaving,
      errorMessage: state.isError ? l10n.commonSaveFailed : null,
      onSubmit: enabled && !isImageBusy ? () => unawaited(onSave()) : null,
      onCancel: onCancel,
      children: [
        TfCheckbox(
          label: l10n.adminMemberFormPhotoConsent,
          value: state.photoConsent,
          onChanged: enabled ? onPhotoConsentChanged : null,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controllerOf(AdminMemberField.name),
              builder: (context, name, _) {
                final trimmedName = name.text.trim();
                return TfImageUploadField(
                  owner: owner,
                  path: state.imagePath,
                  label: l10n.adminMemberFormPhoto,
                  placeholderLabel: trimmedName.isEmpty
                      ? l10n.adminMemberFormPhoto
                      : trimmedName,
                  aspectRatio: 1,
                  circular: true,
                  allowRemove: true,
                  enabled: enabled,
                  pickEnabled: state.photoConsent,
                  onChanged: onImagePathChanged,
                );
              },
            ),
            if (!state.photoConsent) ...[
              TfGap.h8,
              Text(
                l10n.adminMemberFormPhotoConsentHint,
                style: tf.text.caption.copyWith(color: tf.colors.textMuted),
              ),
            ],
          ],
        ),
        TfTextField(
          label: l10n.adminMemberFormName,
          controller: controllerOf(AdminMemberField.name),
          focusNode: focusNodeOf(AdminMemberField.name),
          errorText: state.errors[AdminMemberField.name]?.message(l10n),
          enabled: enabled,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onFieldChanged(AdminMemberField.name),
        ),
        TfTextField(
          label: l10n.adminMemberFormTitle,
          hint: l10n.adminMemberFormTitleHint,
          controller: controllerOf(AdminMemberField.title),
          focusNode: focusNodeOf(AdminMemberField.title),
          errorText: state.errors[AdminMemberField.title]?.message(l10n),
          enabled: enabled,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onFieldChanged(AdminMemberField.title),
        ),
        TfTextField(
          label: l10n.formDescription,
          controller: controllerOf(AdminMemberField.description),
          focusNode: focusNodeOf(AdminMemberField.description),
          errorText: state.errors[AdminMemberField.description]?.message(l10n),
          maxLines: 4,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onFieldChanged(AdminMemberField.description),
        ),
        TfTextField(
          label: l10n.formDisplayOrder,
          hint: l10n.formDisplayOrderHint,
          controller: controllerOf(AdminMemberField.displayOrder),
          focusNode: focusNodeOf(AdminMemberField.displayOrder),
          errorText: state.errors[AdminMemberField.displayOrder]?.message(l10n),
          keyboardType: TextInputType.number,
          enabled: enabled,
          textInputAction: TextInputAction.done,
          onChanged: (_) => onFieldChanged(AdminMemberField.displayOrder),
        ),
        TfSwitch(
          label: l10n.adminMemberFormIsActive,
          description: l10n.adminMemberFormIsActiveHint,
          value: isActive,
          onChanged: enabled
              ? (value) => setState(() => isActive = value)
              : null,
        ),
      ],
    );
  }
}
