import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_state.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_member_form_view_model.dart';
import 'package:gu_teknofest/features/admin/members/view/admin_member_form_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';

mixin AdminMemberFormMixin on ConsumerState<AdminMemberFormView> {
  final Map<AdminMemberField, TextEditingController> controllers = {
    for (final field in AdminMemberField.values) field: TextEditingController(),
  };
  final Map<AdminMemberField, FocusNode> focusNodes = {
    for (final field in AdminMemberField.values) field: FocusNode(),
  };
  bool _initialized = false;
  bool isActive = true;

  bool get isInitialized => _initialized;
  TextEditingController controllerOf(AdminMemberField field) =>
      controllers[field]!;
  FocusNode focusNodeOf(AdminMemberField field) => focusNodes[field]!;

  @override
  void initState() {
    super.initState();
    unawaited(Future.microtask(_load));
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
    await ref
        .read(adminMemberFormViewModelProvider.notifier)
        .load(id: widget.id);
    if (!mounted) return;
    final state = ref.read(adminMemberFormViewModelProvider);
    if (state.isLoadError || state.isNotFound || _initialized) return;
    final original = state.original;
    if (original != null) {
      controllerOf(AdminMemberField.name).text = original.name;
      controllerOf(AdminMemberField.title).text = original.title;
      controllerOf(AdminMemberField.description).text =
          original.description ?? '';
      controllerOf(AdminMemberField.displayOrder).text =
          '${original.displayOrder}';
      isActive = original.isActive;
    } else {
      controllerOf(AdminMemberField.displayOrder).text =
          '${state.suggestedOrder}';
    }
    setState(() => _initialized = true);
  }

  void onFieldChanged(AdminMemberField field) =>
      ref.read(adminMemberFormViewModelProvider.notifier).clearError(field);

  /// "Üyenin açık rızası alındı" kutusunu değiştirir (kayda yazılmaz).
  void onPhotoConsentChanged(bool value) => ref
      .read(adminMemberFormViewModelProvider.notifier)
      .setPhotoConsent(value);

  /// Profil fotoğrafının yolunu günceller; `null` kaldırır ve dosyanın
  /// Storage'da kaldığını bildirir (D-47).
  void onImagePathChanged(String? path) {
    ref.read(adminMemberFormViewModelProvider.notifier).setImagePath(path);
    if (path == null) {
      showTfSnackBar(context, context.l10n.adminMemberFormPhotoRemovedNote);
    }
  }

  void onCancel() => const AdminMembersRoute().go(context);

  Future<void> onSave() async {
    final notifier = ref.read(adminMemberFormViewModelProvider.notifier);
    await notifier.save(
      name: controllerOf(AdminMemberField.name).text,
      title: controllerOf(AdminMemberField.title).text,
      description: controllerOf(AdminMemberField.description).text,
      displayOrder: controllerOf(AdminMemberField.displayOrder).text,
      isActive: isActive,
    );
    if (!mounted) return;
    final state = ref.read(adminMemberFormViewModelProvider);
    if (state.saved != null) {
      showTfSnackBar(context, context.l10n.commonSaved);
      const AdminMembersRoute().go(context);
      return;
    }
    final first = notifier.firstErrorField(
      state.errors,
      AdminMemberField.values,
    );
    if (first != null) focusNodeOf(first).requestFocus();
  }
}
