import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/core/di/app_provider_mixin.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_state.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_view_model.dart';
import 'package:gu_teknofest/features/auth/view/mixin/admin_login_mixin.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/navigation/routes/app_routes.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Yönetici giriş ekranı (`/admin/login`).
///
/// Oturum durumu bilinmiyorken (`AuthStatus.unknown`) bekleme görünümü gösterir.
/// Başarılı girişte kendi yönlendirme yapmaz; oturum akışı güncellenince router
/// `/admin` adresine götürür.
class AdminLoginView extends ConsumerStatefulWidget {
  /// Yönetici giriş ekranını oluşturur.
  const AdminLoginView({super.key});

  @override
  ConsumerState<AdminLoginView> createState() => _AdminLoginViewState();
}

class _AdminLoginViewState extends ConsumerState<AdminLoginView>
    with AppProviderMixin, AdminLoginMixin {
  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    if (session.status == AuthStatus.unknown) {
      return Scaffold(
        backgroundColor: colors.surface,
        body: const Center(child: TfLoadingState()),
      );
    }

    final state = ref.watch(adminLoginViewModelProvider);
    final notifier = ref.read(adminLoginViewModelProvider.notifier);
    final errorMessage = _errorText(state, l10n);

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: context.pageGutter,
              vertical: TfSpacing.s32,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: TfSizes.authCardMaxWidth,
              ),
              child: TfCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: TfLogo(
                        size: TfSizes.headerLogoLarge,
                        plate: true,
                      ),
                    ),
                    TfGap.h16,
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.adminLoginTitle,
                        textAlign: TextAlign.center,
                        style: tf.text.headline.copyWith(color: colors.deep),
                      ),
                    ),
                    TfGap.h8,
                    Text(
                      l10n.adminLoginSubtitle,
                      textAlign: TextAlign.center,
                      style: tf.text.bodySmall.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    TfGap.h24,
                    if (errorMessage != null) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          errorMessage,
                          style: tf.text.bodySmall.copyWith(
                            color: colors.danger,
                          ),
                        ),
                      ),
                      TfGap.h16,
                    ],
                    AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TfTextField(
                            label: l10n.adminLoginEmail,
                            controller: emailController,
                            focusNode: emailFocusNode,
                            enabled: !state.isSubmitting,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            errorText: state.errors[AdminLoginField.email]
                                ?.message(l10n),
                            onChanged: (_) =>
                                notifier.clearError(AdminLoginField.email),
                            onSubmitted: (_) =>
                                passwordFocusNode.requestFocus(),
                          ),
                          TfGap.h16,
                          TfTextField(
                            label: l10n.adminLoginPassword,
                            controller: passwordController,
                            focusNode: passwordFocusNode,
                            enabled: !state.isSubmitting,
                            obscureText: obscurePassword,
                            autofillHints: const [AutofillHints.password],
                            textInputAction: TextInputAction.done,
                            errorText: state.errors[AdminLoginField.password]
                                ?.message(l10n),
                            onChanged: (_) =>
                                notifier.clearError(AdminLoginField.password),
                            onSubmitted: (_) => unawaited(onSubmit()),
                            suffixAction: TfIconButton(
                              icon: obscurePassword
                                  ? TfIcons.visibility
                                  : TfIcons.visibilityOff,
                              label: obscurePassword
                                  ? l10n.adminLoginShowPassword
                                  : l10n.adminLoginHidePassword,
                              onPressed: state.isSubmitting
                                  ? null
                                  : togglePasswordVisibility,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TfGap.h24,
                    TfButton(
                      label: l10n.adminLoginSubmit,
                      isLoading: state.isSubmitting,
                      expand: true,
                      onPressed: () => unawaited(onSubmit()),
                    ),
                    TfGap.h12,
                    TfButton(
                      variant: TfButtonVariant.secondary,
                      label: l10n.adminLoginBackToSite,
                      expand: true,
                      onPressed: state.isSubmitting
                          ? null
                          : () => const LandingRoute().go(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String? _errorText(AdminLoginState state, AppLocalizations l10n) =>
      switch (state.error) {
        null => null,
        AdminLoginError.invalidCredentials => l10n.adminLoginErrorInvalid,
        AdminLoginError.lockedOut => l10n.adminLoginErrorLocked(
          _ceilingSeconds(state.lockedFor),
        ),
        AdminLoginError.notAdmin => l10n.adminLoginErrorNotAdmin,
        AdminLoginError.userDisabled => l10n.adminLoginErrorDisabled,
        AdminLoginError.tooManyRequests => l10n.adminLoginErrorTooMany,
        AdminLoginError.network => l10n.adminLoginErrorNetwork,
        AdminLoginError.unknown => l10n.adminLoginErrorUnknown,
      };

  static int _ceilingSeconds(Duration? duration) {
    final ms = duration?.inMilliseconds ?? 0;
    if (ms <= 0) return 1;
    return (ms + Duration.millisecondsPerSecond - 1) ~/
        Duration.millisecondsPerSecond;
  }
}
