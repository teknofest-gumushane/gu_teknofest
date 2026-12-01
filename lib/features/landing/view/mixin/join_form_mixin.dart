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
  /// Her form alanı için metin denetleyicisi.
  final Map<JoinFormField, TextEditingController> controllers = {
    for (final field in JoinFormField.values) field: TextEditingController(),
  };

  /// Her form alanı için odak düğümü.
  final Map<JoinFormField, FocusNode> focusNodes = {
    for (final field in JoinFormField.values) field: FocusNode(),
  };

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
    );
    if (!mounted) return;
    final errors = ref.read(joinFormViewModelProvider).errors;
    final firstInvalid = notifier.firstErrorField(errors, JoinFormField.values);
    if (firstInvalid != null) {
      focusNodeOf(firstInvalid).requestFocus();
    }
  }
}
