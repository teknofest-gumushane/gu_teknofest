import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_login_view_model.g.dart';

/// Yönetici giriş ekranının view model'i.
///
/// Alan doğrulaması, [LoginThrottle] kilidi ve [AuthRepository.signIn]
/// çağrısını yönetir. E-posta ve şifreyi asla loglamaz, şifreyi state'te
/// saklamaz.
@riverpod
final class AdminLoginViewModel extends _$AdminLoginViewModel
    with ProjectDependencyMixin, FormValidationMixin<AdminLoginField> {
  @override
  AdminLoginState build() => const AdminLoginState();

  /// Doğrular, kilidi denetler ve giriş yapar. Gönderim sürüyorsa hiçbir şey
  /// yapmaz.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (state.isSubmitting) return;

    final errors = validateFields({
      AdminLoginField.email: () => emailError(email),
      AdminLoginField.password: () => requiredError(password),
    });
    if (errors.isNotEmpty) {
      state = state.copyWith(
        errors: Map.unmodifiable(errors),
        clearError: true,
      );
      return;
    }

    if (loginThrottle.check(email) != null) {
      state = state.copyWith(
        errors: const {},
        error: AdminLoginError.lockedOut,
        lockedFor: loginThrottle.remaining(email),
      );
      return;
    }

    state = state.copyWith(
      errors: const {},
      isSubmitting: true,
      clearError: true,
    );

    final result = await authRepository.signIn(
      email: email,
      password: password,
    );
    if (!ref.mounted) return;

    switch (result) {
      case FirebaseSuccess(:final data):
        loginThrottle.reset(email);
        if (data.isAdmin) {
          state = state.copyWith(isSubmitting: false, clearError: true);
        } else {
          final signOutResult = await authRepository.signOut();
          if (signOutResult case FirebaseFailure(:final error)) {
            AppLogger.warn('Yetkisiz oturum kapatılamadı: ${error.name}');
          }
          if (!ref.mounted) return;
          state = state.copyWith(
            isSubmitting: false,
            error: AdminLoginError.notAdmin,
          );
        }
      case FirebaseFailure(:final error):
        AppLogger.warn('Yönetici girişi başarısız: ${error.name}');
        if (error == AuthError.invalidCredentials) {
          loginThrottle.recordFailure(email);
        }
        state = state.copyWith(
          isSubmitting: false,
          error: _mapAuthError(error),
        );
    }
  }

  /// Verilen alanın doğrulama hatasını temizler.
  void clearError(AdminLoginField field) {
    if (!state.errors.containsKey(field)) return;
    final next = Map<AdminLoginField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(next));
  }

  static AdminLoginError _mapAuthError(AuthError error) => switch (error) {
    AuthError.invalidCredentials => AdminLoginError.invalidCredentials,
    AuthError.userDisabled => AdminLoginError.userDisabled,
    AuthError.tooManyRequests => AdminLoginError.tooManyRequests,
    AuthError.network => AdminLoginError.network,
    _ => AdminLoginError.unknown,
  };
}
