import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_view_model.dart';
import 'package:gu_teknofest/features/admin/events/view/mixin/admin_event_form_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';

class AdminEventFormView extends ConsumerStatefulWidget {
  const AdminEventFormView({this.id, super.key});
  final String? id;

  @override
  ConsumerState<AdminEventFormView> createState() => _AdminEventFormViewState();
}

class _AdminEventFormViewState extends ConsumerState<AdminEventFormView>
    with AdminEventFormMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminEventFormViewModelProvider);
    return AdminPageFrame(
      title: widget.id == null
          ? l10n.adminEventFormCreateTitle
          : l10n.adminEventFormEditTitle,
      child: PopScope(
        canPop: !state.isSaving,
        child: _buildBody(context, l10n, state),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    AdminEventFormState state,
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
    if (state.isLoading || !isInitialized) return const TfLoadingState();
    final enabled = !state.isSaving;
    return TfFormScaffold(
      isSubmitting: state.isSaving,
      errorMessage: state.isError ? l10n.commonSaveFailed : null,
      onSubmit: () => unawaited(onSave()),
      onCancel: onCancel,
      children: [
        TfTextField(
          label: l10n.adminEventFormName,
          controller: controllerOf(AdminEventField.name),
          focusNode: focusNodeOf(AdminEventField.name),
          errorText: state.errors[AdminEventField.name]?.message(l10n),
          textInputAction: TextInputAction.next,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminEventField.name),
        ),
        TfTextField(
          label: l10n.formDescription,
          controller: controllerOf(AdminEventField.description),
          focusNode: focusNodeOf(AdminEventField.description),
          errorText: state.errors[AdminEventField.description]?.message(l10n),
          maxLines: 4,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminEventField.description),
        ),
        _DateTimeFields(
          date: selectedDate,
          hour: selectedHour,
          minute: selectedMinute,
          dateError: state.errors[AdminEventField.date]?.message(l10n),
          timeError: state.errors[AdminEventField.time]?.message(l10n),
          enabled: enabled,
          onDate: pickDate,
          onTime: pickTime,
        ),
        TfTextField(
          label: l10n.adminEventFormLocation,
          hint: l10n.adminEventFormLocationHint,
          controller: controllerOf(AdminEventField.location),
          focusNode: focusNodeOf(AdminEventField.location),
          errorText: state.errors[AdminEventField.location]?.message(l10n),
          textInputAction: TextInputAction.next,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminEventField.location),
        ),
        TfTextField(
          label: l10n.adminEventFormPlace,
          hint: l10n.adminEventFormPlaceHint,
          controller: controllerOf(AdminEventField.place),
          focusNode: focusNodeOf(AdminEventField.place),
          errorText: state.errors[AdminEventField.place]?.message(l10n),
          textInputAction: TextInputAction.done,
          enabled: enabled,
          onChanged: (_) => onFieldChanged(AdminEventField.place),
        ),
        if (widget.id != null && state.original != null)
          Text(
            l10n.adminEventFormImagesInfo(state.original!.images.length),
            style: context.tf.text.bodySmall.copyWith(
              color: context.tf.colors.textMuted,
            ),
          ),
        if (widget.id != null)
          Text(
            l10n.formImageUploadLater,
            style: context.tf.text.bodySmall.copyWith(
              color: context.tf.colors.textMuted,
            ),
          ),
      ],
    );
  }
}

class _DateTimeFields extends StatelessWidget {
  const _DateTimeFields({
    required this.date,
    required this.hour,
    required this.minute,
    required this.dateError,
    required this.timeError,
    required this.enabled,
    required this.onDate,
    required this.onTime,
  });

  final DateTime? date;
  final int? hour;
  final int? minute;
  final String? dateError;
  final String? timeError;
  final bool enabled;
  final VoidCallback onDate;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateButton = _PickerField(
      label: l10n.adminEventFormDate,
      text: date?.trLongDate ?? l10n.adminEventFormPickDate,
      errorText: dateError,
      icon: TfIcons.calendar,
      enabled: enabled,
      onPressed: onDate,
    );
    final timeButton = _PickerField(
      label: l10n.adminEventFormTime,
      text: hour == null || minute == null
          ? l10n.adminEventFormPickTime
          : '${hour!.toString().padLeft(2, '0')}:${minute!.toString().padLeft(2, '0')}',
      errorText: timeError,
      icon: TfIcons.schedule,
      enabled: enabled,
      onPressed: onTime,
    );
    if (context.isMobile) {
      return Column(children: [dateButton, TfGap.h16, timeButton]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: dateButton),
        TfGap.w16,
        Expanded(child: timeButton),
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.text,
    required this.errorText,
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final String text;
  final String? errorText;
  final TfIconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: tf.text.label.copyWith(color: tf.colors.deep)),
        TfGap.h8,
        TfButton(
          label: text,
          icon: icon,
          variant: TfButtonVariant.secondary,
          expand: true,
          onPressed: enabled ? onPressed : null,
        ),
        if (errorText != null) ...[
          TfGap.h4,
          Semantics(
            liveRegion: true,
            child: Text(
              errorText!,
              style: tf.text.caption.copyWith(color: tf.colors.danger),
            ),
          ),
        ],
      ],
    );
  }
}
