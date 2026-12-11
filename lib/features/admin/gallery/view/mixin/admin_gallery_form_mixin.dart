import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_state.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_form_view_model.dart';
import 'package:gu_teknofest/features/admin/gallery/view/admin_gallery_item_form_view.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/navigation/routes/admin_routes.dart';
import 'package:gu_teknofest/product/widget/tf_snack_bar.dart';
import 'package:material_ui/material_ui.dart';

/// [AdminGalleryItemFormView]'in denetleyicilerini, odak düğümlerini, başlangıç
/// yüklemesini ve kaydetme akışını yönetir.
mixin AdminGalleryFormMixin on ConsumerState<AdminGalleryItemFormView> {
  /// Her form alanı için metin denetleyicisi.
  final Map<AdminGalleryField, TextEditingController> controllers = {
    for (final field in AdminGalleryField.values)
      field: TextEditingController(),
  };

  /// Her form alanı için odak düğümü.
  final Map<AdminGalleryField, FocusNode> focusNodes = {
    for (final field in AdminGalleryField.values) field: FocusNode(),
  };

  bool _isInitialized = false;

  /// İlk yükleme tamamlanıp alanlar dolduruldu mu.
  bool get isInitialized => _isInitialized;

  /// [field] alanının metin denetleyicisi.
  TextEditingController controllerOf(AdminGalleryField field) =>
      controllers[field]!;

  /// [field] alanının odak düğümü.
  FocusNode focusNodeOf(AdminGalleryField field) => focusNodes[field]!;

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
    await ref.read(adminGalleryFormViewModelProvider.notifier).load(widget.id);
    if (!mounted) return;

    final state = ref.read(adminGalleryFormViewModelProvider);
    final original = state.original;
    if (state.isLoadError || state.isNotFound || original == null) return;

    if (!_isInitialized) {
      controllerOf(AdminGalleryField.title).text = original.title;
      controllerOf(AdminGalleryField.description).text =
          original.description ?? '';
      controllerOf(AdminGalleryField.displayOrder).text =
          '${original.displayOrder}';
      setState(() => _isInitialized = true);
    }
  }

  /// Kullanıcı [field] alanını düzenlediğinde o alanın hatasını kaldırır.
  void onFieldChanged(AdminGalleryField field) {
    ref.read(adminGalleryFormViewModelProvider.notifier).clearError(field);
  }

  /// Kaydetmeden galeri listesine döner.
  void onCancel() => const AdminGalleryRoute().go(context);

  /// Formu doğrular ve kaydeder; başarıda bildirimle listeye döner, doğrulama
  /// hatasında ilk hatalı alana odaklanır.
  Future<void> onSave() async {
    final notifier = ref.read(adminGalleryFormViewModelProvider.notifier);
    await notifier.save(
      title: controllerOf(AdminGalleryField.title).text,
      description: controllerOf(AdminGalleryField.description).text,
      displayOrder: controllerOf(AdminGalleryField.displayOrder).text,
    );
    if (!mounted) return;

    final state = ref.read(adminGalleryFormViewModelProvider);
    if (state.saved != null) {
      showTfSnackBar(context, context.l10n.commonSaved);
      const AdminGalleryRoute().go(context);
      return;
    }

    final firstInvalid = notifier.firstErrorField(
      state.errors,
      AdminGalleryField.values,
    );
    if (firstInvalid != null) {
      focusNodeOf(firstInvalid).requestFocus();
    }
  }
}
