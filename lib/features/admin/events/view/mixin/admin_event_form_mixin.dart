import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/core/constants/app_durations.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_view_model.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_event_form_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

mixin AdminEventFormMixin on ConsumerState<AdminEventFormView> {
  final Map<AdminEventField, TextEditingController> controllers = {
    for (final field in [
      AdminEventField.name,
      AdminEventField.description,
      AdminEventField.location,
      AdminEventField.place,
    ])
      field: TextEditingController(),
  };
  final Map<AdminEventField, FocusNode> focusNodes = {
    for (final field in AdminEventField.values) field: FocusNode(),
  };
  DateTime? selectedDate;
  int? selectedHour;
  int? selectedMinute;
  bool _isInitialized = false;

  /// Görsel satırlarının kalıcı anahtarları (`images` sırasıyla). Satırın
  /// metin denetleyicileri kaldırma sonrası yanlış görsele geçmesin diye
  /// konumdan bağımsızdır; yeni görsel sona eklendikçe uzatılır.
  final List<Key> _imageRowKeys = [];

  bool get isInitialized => _isInitialized;
  TextEditingController controllerOf(AdminEventField field) =>
      controllers[field]!;
  FocusNode focusNodeOf(AdminEventField field) => focusNodes[field]!;

  @override
  void initState() {
    super.initState();
    if (widget.id == null) {
      _isInitialized = true;
      unawaited(Future<void>.microtask(_startNew));
    } else {
      unawaited(Future<void>.microtask(_load));
    }
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    for (final node in focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> onRetryLoad() => _load();

  /// Yeni etkinlik için görsel klasörü kimliğini ayırır.
  void _startNew() {
    if (!mounted) return;
    ref.read(adminEventFormViewModelProvider.notifier).startNew();
  }

  Future<void> _load() async {
    final id = widget.id;
    if (!mounted || id == null) return;
    await ref.read(adminEventFormViewModelProvider.notifier).load(id);
    if (!mounted) return;
    final state = ref.read(adminEventFormViewModelProvider);
    final original = state.original;
    if (state.isLoadError || state.isNotFound || original == null) return;
    if (_isInitialized) return;
    controllerOf(AdminEventField.name).text = original.name;
    controllerOf(AdminEventField.description).text = original.description;
    controllerOf(AdminEventField.location).text = original.location;
    controllerOf(AdminEventField.place).text = original.place;
    final istanbul = original.eventTime.inIstanbul;
    selectedDate = DateTime(istanbul.year, istanbul.month, istanbul.day);
    selectedHour = istanbul.hour;
    selectedMinute = istanbul.minute;
    setState(() => _isInitialized = true);
  }

  void onFieldChanged(AdminEventField field) =>
      ref.read(adminEventFormViewModelProvider.notifier).clearError(field);

  void onCancel() => const AdminEventsRoute().go(context);

  /// [index]'teki görsel satırının kalıcı anahtarı.
  Key imageRowKey(int index) {
    while (_imageRowKeys.length <= index) {
      _imageRowKeys.add(UniqueKey());
    }
    return _imageRowKeys[index];
  }

  /// Görselleri seçtirip toplu yükler (view model) ve özet bildirimini
  /// gösterir; seçim kesildiyse bildirime sınır bilgisi de eklenir.
  Future<void> addImages() async {
    final summary = await ref
        .read(adminEventFormViewModelProvider.notifier)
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

  /// Yükleme ilerleme listesini kapatır.
  void clearUploads() =>
      ref.read(adminEventFormViewModelProvider.notifier).clearUploads();

  /// [index]'teki görseli listeden çıkarır; dosya silinmez (D-47).
  void removeImage(int index) {
    if (index < _imageRowKeys.length) _imageRowKeys.removeAt(index);
    ref.read(adminEventFormViewModelProvider.notifier).removeImage(index);
  }

  Future<void> pickDate() async {
    final now = ref
        .read(adminEventFormViewModelProvider.notifier)
        .appClock
        .nowUtc();
    final base = now.inIstanbul;
    final today = DateTime.utc(base.year, base.month, base.day);
    final initial = selectedDate ?? DateTime(base.year, base.month, base.day);
    var firstDate = _calendarDay(
      today.subtract(AppDurations.eventPickerRange),
    );
    var lastDate = _calendarDay(today.add(AppDurations.eventPickerRange));
    // Aralık dışındaki eski ya da çok ileri bir kayıt seçiciyi bozmasın.
    if (initial.isBefore(firstDate)) firstDate = initial;
    if (initial.isAfter(lastDate)) lastDate = initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null || !mounted) return;
    setState(() => selectedDate = picked);
    onFieldChanged(AdminEventField.date);
  }

  /// Takvim günü (yerel gece yarısı) olarak [utcDay]'in yıl / ay / günü.
  DateTime _calendarDay(DateTime utcDay) =>
      DateTime(utcDay.year, utcDay.month, utcDay.day);

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: selectedHour ?? 12,
        minute: selectedMinute ?? 0,
      ),
      helpText: context.l10n.adminEventFormTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      selectedHour = picked.hour;
      selectedMinute = picked.minute;
    });
    onFieldChanged(AdminEventField.time);
  }

  Future<void> onSave() async {
    final notifier = ref.read(adminEventFormViewModelProvider.notifier);
    await notifier.save(
      name: controllerOf(AdminEventField.name).text,
      description: controllerOf(AdminEventField.description).text,
      date: selectedDate,
      hour: selectedHour,
      minute: selectedMinute,
      location: controllerOf(AdminEventField.location).text,
      place: controllerOf(AdminEventField.place).text,
    );
    if (!mounted) return;
    final state = ref.read(adminEventFormViewModelProvider);
    if (state.saved != null) {
      showTfSnackBar(context, context.l10n.commonSaved);
      const AdminEventsRoute().go(context);
      return;
    }
    final first = notifier.firstErrorField(
      state.errors,
      AdminEventField.values,
    );
    if (first == null) return;
    // Tarih ve saat düğümleri seçici düğmesini sarar; odak içindeki düğmeye
    // verilir. Metin alanlarında düğümün kendisi odaklanır.
    final node = focusNodeOf(first);
    (node.traversalDescendants.firstOrNull ?? node).requestFocus();
  }
}
