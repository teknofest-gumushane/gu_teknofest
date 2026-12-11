import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_state.dart';
import 'package:gu_teknofest/features/admin/projects/provider/admin_project_form_view_model.dart';
import 'package:gu_teknofest/features/admin/projects/view/admin_project_form_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// [AdminProjectFormView]'in denetleyicilerini, odak düğümlerini, başlangıç
/// yüklemesini ve kaydetme akışını yönetir.
mixin AdminProjectFormMixin on ConsumerState<AdminProjectFormView> {
  /// Her form alanı için metin denetleyicisi.
  final Map<AdminProjectField, TextEditingController> controllers = {
    for (final field in AdminProjectField.values)
      field: TextEditingController(),
  };

  /// Her form alanı için odak düğümü.
  final Map<AdminProjectField, FocusNode> focusNodes = {
    for (final field in AdminProjectField.values) field: FocusNode(),
  };

  bool _isInitialized = false;

  /// İlk yükleme tamamlanıp alanlar dolduruldu mu.
  bool get isInitialized => _isInitialized;

  /// [field] alanının metin denetleyicisi.
  TextEditingController controllerOf(AdminProjectField field) =>
      controllers[field]!;

  /// [field] alanının odak düğümü.
  FocusNode focusNodeOf(AdminProjectField field) => focusNodes[field]!;

  @override
  void initState() {
    super.initState();
    unawaited(Future<void>.microtask(_load));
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

  /// Yükleme hatasında kaydı yeniden okur.
  Future<void> onRetryLoad() => _load();

  Future<void> _load() async {
    if (!mounted) return;
    await ref
        .read(adminProjectFormViewModelProvider.notifier)
        .load(id: widget.id);
    if (!mounted) return;

    final state = ref.read(adminProjectFormViewModelProvider);
    if (state.isLoadError || state.isNotFound) return;

    if (!_isInitialized) {
      final original = state.original;
      if (original != null) {
        controllerOf(AdminProjectField.name).text = original.name;
        controllerOf(AdminProjectField.description).text = original.description;
        controllerOf(AdminProjectField.displayOrder).text =
            '${original.displayOrder}';
      } else {
        controllerOf(AdminProjectField.displayOrder).text =
            '${state.suggestedOrder}';
      }
      setState(() => _isInitialized = true);
    }
  }

  /// Kullanıcı [field] alanını düzenlediğinde o alanın hatasını kaldırır.
  void onFieldChanged(AdminProjectField field) {
    ref.read(adminProjectFormViewModelProvider.notifier).clearError(field);
  }

  /// Etiket alanındaki metni ekler; eklendiyse alanı temizler ve odakta tutar.
  void onAddTag() {
    final controller = controllerOf(AdminProjectField.tags);
    final added = ref
        .read(adminProjectFormViewModelProvider.notifier)
        .addTag(controller.text);
    if (added) {
      controller.clear();
    }
    focusNodeOf(AdminProjectField.tags).requestFocus();
  }

  /// [tag] etiketini form listesinden kaldırır.
  void onRemoveTag(String tag) {
    ref.read(adminProjectFormViewModelProvider.notifier).removeTag(tag);
  }

  /// Proje durumunu günceller.
  void onStatusSelected(ProjectStatus status) {
    ref.read(adminProjectFormViewModelProvider.notifier).setStatus(status);
  }

  /// Kapak görselinin yolunu günceller; `null` kaldırır (dosya silinmez).
  void onImagePathChanged(String? path) {
    ref.read(adminProjectFormViewModelProvider.notifier).setImagePath(path);
  }

  /// Kaydetmeden projeler listesine döner.
  void onCancel() => const AdminProjectsRoute().go(context);

  /// Formu doğrular ve kaydeder; başarıda bildirimle listeye döner, doğrulama
  /// hatasında ilk hatalı alana odaklanır.
  Future<void> onSave() async {
    final notifier = ref.read(adminProjectFormViewModelProvider.notifier);
    await notifier.save(
      name: controllerOf(AdminProjectField.name).text,
      description: controllerOf(AdminProjectField.description).text,
      displayOrder: controllerOf(AdminProjectField.displayOrder).text,
    );
    if (!mounted) return;

    final state = ref.read(adminProjectFormViewModelProvider);
    if (state.saved != null) {
      showTfSnackBar(context, context.l10n.commonSaved);
      const AdminProjectsRoute().go(context);
      return;
    }

    final firstInvalid = notifier.firstErrorField(
      state.errors,
      AdminProjectField.values,
    );
    if (firstInvalid != null) {
      focusNodeOf(firstInvalid).requestFocus();
    }
  }
}
