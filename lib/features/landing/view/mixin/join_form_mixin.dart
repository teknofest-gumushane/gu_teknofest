import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_state.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_view_model.dart';
import 'package:gu_teknofest/features/landing/view/widget/join_form_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// [JoinFormDialog]'un denetleyicilerini, odak düğümlerini ve gönderim akışını
/// yönetir.
mixin JoinFormMixin on ConsumerState<JoinFormDialog> {
  /// Metin girişi olan form alanları için metin denetleyicisi.
  final Map<JoinFormField, TextEditingController> controllers = {
    for (final field in JoinFormField.values)
      if (field.isText) field: TextEditingController(),
  };

  /// Her form alanı için odak düğümü.
  final Map<JoinFormField, FocusNode> focusNodes = {
    for (final field in JoinFormField.values) field: FocusNode(),
  };

  /// KVKK açık rıza onay kutusu işaretli mi.
  bool kvkkConsent = false;

  /// [field] alanının metin denetleyicisi.
  TextEditingController controllerOf(JoinFormField field) =>
      controllers[field]!;

  /// [field] alanının odak düğümü.
  FocusNode focusNodeOf(JoinFormField field) => focusNodes[field]!;

  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() async {
        if (!mounted) return;
        await ref.read(clubInfoViewModelProvider.notifier).fetch();
      }),
    );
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

  /// Kullanıcı [field] alanını düzenlediğinde o alanın hatasını temizler.
  void onFieldChanged(JoinFormField field) {
    ref.read(joinFormViewModelProvider.notifier).clearError(field);
  }

  /// KVKK açık rıza kutusu değiştiğinde durumu günceller ve hatasını temizler.
  void onConsentChanged(bool value) {
    setState(() => kvkkConsent = value);
    ref
        .read(joinFormViewModelProvider.notifier)
        .clearError(JoinFormField.kvkkConsent);
  }

  /// Formu doğrular ve gönderir; doğrulama hatası varsa ilk hatalı alana
  /// odaklanır.
  Future<void> onSubmit() async {
    final notifier = ref.read(joinFormViewModelProvider.notifier);
    await notifier.submit(
      firstName: controllerOf(JoinFormField.firstName).text,
      lastName: controllerOf(JoinFormField.lastName).text,
      classYear: controllerOf(JoinFormField.classYear).text,
      department: controllerOf(JoinFormField.department).text,
      email: controllerOf(JoinFormField.email).text,
      phone: controllerOf(JoinFormField.phone).text,
      about: controllerOf(JoinFormField.about).text,
      kvkkAccepted: kvkkConsent,
    );
    if (!mounted) return;
    final errors = ref.read(joinFormViewModelProvider).errors;
    final firstInvalid = notifier.firstErrorField(errors, JoinFormField.values);
    if (firstInvalid != null) {
      focusNodeOf(firstInvalid).requestFocus();
    }
  }
}
