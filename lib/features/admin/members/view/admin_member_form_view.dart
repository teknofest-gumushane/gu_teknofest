import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_state.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_view_model.dart';
import 'package:gu_teknofest/features/admin/members/view/mixin/admin_member_form_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Admin üye ekleme/düzenleme yer tutucu sayfası (#68).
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
    final enabled = !state.isSaving;
    return TfFormScaffold(
      isSubmitting: state.isSaving,
      errorMessage: state.isError ? l10n.commonSaveFailed : null,
      onSubmit: enabled ? () => unawaited(onSave()) : null,
      onCancel: onCancel,
      children: [
        if (state.original?.imagePath case final path? when path.isNotEmpty)
          Row(
            children: [
              SizedBox.square(
                dimension: TfSizes.memberAvatar,
                child: ClipRRect(
                  borderRadius: TfRadius.pillAll,
                  child: TfNetworkImage(
                    path: path,
                    placeholderLabel: state.original!.name,
                    aspectRatio: 1,
                  ),
                ),
              ),
              TfGap.w12,
              Flexible(child: Text(l10n.formImageUploadLater)),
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
