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
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:gu_teknofest/product/widget/tf_image_batch_progress.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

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
    if (state.isLoading) return const TfLoadingState();
    if (state.isNotFound) {
      return TfEmptyState(
        title: l10n.commonRecordNotFound,
        actionLabel: l10n.commonBackToList,
        onAction: onCancel,
      );
    }
    if (!isInitialized) return const TfLoadingState();
    final enabled = !state.isSaving;
    return TfFormScaffold(
      isSubmitting: state.isSaving,
      errorMessage: state.isError ? l10n.commonSaveFailed : null,
      // Yükleme sürerken kaydedilmez; yüklenen görseller kayda girmeyebilir.
      onSubmit: state.isUploading ? null : () => unawaited(onSave()),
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
          dateFocusNode: focusNodeOf(AdminEventField.date),
          timeFocusNode: focusNodeOf(AdminEventField.time),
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
        _EventImagesSection(
          state: state,
          enabled: enabled,
          rowKeyOf: imageRowKey,
          onAdd: () => unawaited(addImages()),
          onRemove: removeImage,
          onCloseUploads: clearUploads,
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
    required this.dateFocusNode,
    required this.timeFocusNode,
    required this.enabled,
    required this.onDate,
    required this.onTime,
  });

  final DateTime? date;
  final int? hour;
  final int? minute;
  final String? dateError;
  final String? timeError;
  final FocusNode dateFocusNode;
  final FocusNode timeFocusNode;
  final bool enabled;
  final VoidCallback onDate;
  final VoidCallback onTime;

  /// Seçilen gün İstanbul takvimindedir; gösterim cihaz saat diliminden
  /// bağımsız olsun diye önce UTC'ye çevrilir (D-34).
  String? get _dateText {
    final day = date;
    if (day == null) return null;
    return TfDateTimeX.istanbulToUtc(day.year, day.month, day.day).trLongDate;
  }

  /// Seçilen saat İstanbul duvar saatidir. Gün yalnızca biçimlendirme için
  /// gerekir; seçilmediyse herhangi bir gün aynı sonucu verir (sabit UTC+3).
  String? get _timeText {
    final h = hour;
    final m = minute;
    if (h == null || m == null) return null;
    final day = date ?? DateTime.utc(0);
    return TfDateTimeX.istanbulToUtc(day.year, day.month, day.day, h, m).trTime;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateButton = _PickerField(
      label: l10n.adminEventFormDate,
      text: _dateText ?? l10n.adminEventFormPickDate,
      errorText: dateError,
      icon: TfIcons.calendar,
      focusNode: dateFocusNode,
      enabled: enabled,
      onPressed: onDate,
    );
    final timeButton = _PickerField(
      label: l10n.adminEventFormTime,
      text: _timeText ?? l10n.adminEventFormPickTime,
      errorText: timeError,
      icon: TfIcons.schedule,
      focusNode: timeFocusNode,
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
    required this.focusNode,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final String text;
  final String? errorText;
  final TfIconData icon;

  /// İlk hatalı alana odaklanmak için; düğümün kendisi Tab sırasında durak
  /// değildir, odak içindeki düğmeye geçirilir.
  final FocusNode focusNode;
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
        Focus(
          focusNode: focusNode,
          skipTraversal: true,
          child: TfButton(
            label: text,
            icon: icon,
            variant: TfButtonVariant.secondary,
            expand: true,
            onPressed: enabled ? onPressed : null,
          ),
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

/// Formun altındaki "Görseller" bölümü: görsel satırları (ya da boş metni),
/// "Görsel ekle" ve toplu yükleme ilerlemesi.
class _EventImagesSection extends StatelessWidget {
  const _EventImagesSection({
    required this.state,
    required this.enabled,
    required this.rowKeyOf,
    required this.onAdd,
    required this.onRemove,
    required this.onCloseUploads,
  });

  final AdminEventFormState state;
  final bool enabled;
  final Key Function(int index) rowKeyOf;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onCloseUploads;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final l10n = context.l10n;
    final images = state.images;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.adminEventFormImages, style: tf.text.label),
        TfGap.h12,
        if (images.isEmpty)
          Text(
            l10n.adminEventFormImagesEmpty,
            style: tf.text.bodySmall.copyWith(color: tf.colors.textMuted),
          )
        else
          for (var index = 0; index < images.length; index++) ...[
            _EventImageRow(
              key: rowKeyOf(index),
              index: index,
              image: images[index],
              enabled: enabled,
              onRemove: () => onRemove(index),
            ),
            if (index < images.length - 1) TfGap.h24,
          ],
        TfGap.h16,
        Align(
          alignment: Alignment.centerLeft,
          child: TfButton(
            label: l10n.adminEventFormAddImages,
            variant: TfButtonVariant.secondary,
            icon: TfIcons.addPhoto,
            isLoading: state.isUploading,
            onPressed: enabled ? onAdd : null,
          ),
        ),
        if (state.uploads.isNotEmpty) ...[
          TfGap.h12,
          TfImageBatchProgress(
            entries: state.uploads,
            onClose: state.isUploading ? null : onCloseUploads,
          ),
        ],
      ],
    );
  }
}

/// Tek görsel satırı: önizleme, başlık, açıklama ve "Görseli kaldır". Metin
/// denetleyicileri satıra aittir; değişiklik view model'e anında yazılır.
class _EventImageRow extends ConsumerStatefulWidget {
  const _EventImageRow({
    required this.index,
    required this.image,
    required this.enabled,
    required this.onRemove,
    super.key,
  });

  final int index;
  final EventImageModel image;
  final bool enabled;
  final VoidCallback onRemove;

  @override
  ConsumerState<_EventImageRow> createState() => _EventImageRowState();
}

class _EventImageRowState extends ConsumerState<_EventImageRow> {
  late final TextEditingController _title = TextEditingController(
    text: widget.image.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.image.description ?? '',
  );

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _onChanged(String _) => ref
      .read(adminEventFormViewModelProvider.notifier)
      .updateImage(
        widget.index,
        title: _title.text,
        description: _description.text,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final number = widget.index + 1;
    final title = widget.image.title?.trim() ?? '';
    final label = title.isEmpty ? l10n.adminEventFormImageLabel(number) : title;
    final preview = SizedBox(
      width: TfSizes.adminThumbnail,
      child: TfNetworkImage(
        path: widget.image.path,
        placeholderLabel: label,
        semanticLabel: label,
        aspectRatio: TfSizes.galleryAspectRatio,
        borderRadius: TfRadius.smAll,
      ),
    );
    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TfTextField(
          label: l10n.adminEventFormImageTitle,
          controller: _title,
          maxLength: Limits.shortTextMaxLength,
          textInputAction: TextInputAction.next,
          enabled: widget.enabled,
          onChanged: _onChanged,
        ),
        TfGap.h12,
        TfTextField(
          label: l10n.adminEventFormImageDescription,
          controller: _description,
          maxLines: 3,
          maxLength: Limits.longTextMaxLength,
          enabled: widget.enabled,
          onChanged: _onChanged,
        ),
        TfGap.h12,
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            label: l10n.adminEventFormRemoveImage(number),
            button: true,
            enabled: widget.enabled,
            onTap: widget.enabled ? widget.onRemove : null,
            excludeSemantics: true,
            child: TfButton(
              label: l10n.imageUploadRemove,
              variant: TfButtonVariant.secondary,
              icon: TfIcons.close,
              onPressed: widget.enabled ? widget.onRemove : null,
            ),
          ),
        ),
      ],
    );
    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerLeft, child: preview),
          TfGap.h12,
          fields,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        preview,
        TfGap.w16,
        Expanded(child: fields),
      ],
    );
  }
}
