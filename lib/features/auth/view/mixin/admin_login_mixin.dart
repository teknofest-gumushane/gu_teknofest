import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_state.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_view_model.dart';
import 'package:gu_teknofest/features/auth/view/admin_login_view.dart';

/// [AdminLoginView] denetleyicilerini, odak düğümlerini ve gönderim akışını
/// yönetir.
mixin AdminLoginMixin on ConsumerState<AdminLoginView> {
  /// E-posta metin denetleyicisi.
  final TextEditingController emailController = TextEditingController();

  /// Şifre metin denetleyicisi (şifre state'te tutulmaz).
  final TextEditingController passwordController = TextEditingController();

  /// E-posta odak düğümü.
  final FocusNode emailFocusNode = FocusNode();

  /// Şifre odak düğümü.
  final FocusNode passwordFocusNode = FocusNode();

  /// Şifre gizli mi.
  bool obscurePassword = true;

  /// Şifre görünürlüğünü değiştirir.
  void togglePasswordVisibility() {
    setState(() => obscurePassword = !obscurePassword);
  }

  /// Formu gönderir; doğrulama hatası varsa ilk hatalı alana odaklanır, sunucu
  /// ya da kilit hatası dönerse şifre alanını temizler.
  Future<void> onSubmit() async {
    if (ref.read(adminLoginViewModelProvider).isSubmitting) return;
    final notifier = ref.read(adminLoginViewModelProvider.notifier);
    await notifier.signIn(
      email: emailController.text,
      password: passwordController.text,
    );
    if (!mounted) return;

    final state = ref.read(adminLoginViewModelProvider);
    final firstField = notifier.firstErrorField(
      state.errors,
      AdminLoginField.values,
    );
    if (firstField != null) {
      switch (firstField) {
        case AdminLoginField.email:
          emailFocusNode.requestFocus();
        case AdminLoginField.password:
          passwordFocusNode.requestFocus();
      }
      return;
    }

    if (state.error != null) {
      passwordController.clear();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }
}
