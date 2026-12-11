import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_view_model.dart';
import 'package:gu_teknofest/features/admin/events/view/admin_event_form_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:material_ui/material_ui.dart';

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

  bool get isInitialized => _isInitialized;
  TextEditingController controllerOf(AdminEventField field) =>
      controllers[field]!;
  FocusNode focusNodeOf(AdminEventField field) => focusNodes[field]!;

  @override
  void initState() {
    super.initState();
    if (widget.id == null) {
      _isInitialized = true;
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

  Future<void> pickDate() async {
    final now = ref
        .read(adminEventFormViewModelProvider.notifier)
        .appClock
        .nowUtc();
    final base = now.inIstanbul;
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(base.year, base.month, base.day),
      firstDate: DateTime(base.year - 10, base.month, base.day),
      lastDate: DateTime(base.year + 10, base.month, base.day),
    );
    if (picked == null || !mounted) return;
    setState(() => selectedDate = picked);
    onFieldChanged(AdminEventField.date);
  }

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
    if (first != null) focusNodeOf(first).requestFocus();
  }
}
