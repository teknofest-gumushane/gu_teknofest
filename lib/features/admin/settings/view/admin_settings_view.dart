import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_state.dart';
import 'package:gu_teknofest/features/admin/settings/provider/admin_settings_view_model.dart';
import 'package:gu_teknofest/features/admin/settings/view/mixin/admin_settings_mixin.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/image/image_upload_view_model.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_form_scaffold.dart';
import 'package:gu_teknofest/product/widget/tf_image_upload_field.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

/// Admin ayarlar ekranı (`/admin/settings`, #71).
///
/// Yöneticinin kulüp istatistiklerini, başvuru durumunu ve iletişim / sosyal
/// medya adreslerini düzenlemesini ve kulüp logosunu yüklemesini sağlar.
class AdminSettingsView extends ConsumerStatefulWidget {
  /// Ayarlar ekranını oluşturur.
  const AdminSettingsView({super.key});

  @override
  ConsumerState<AdminSettingsView> createState() => _AdminSettingsViewState();
}

class _AdminSettingsViewState extends ConsumerState<AdminSettingsView>
    with AdminSettingsMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(adminSettingsViewModelProvider);

    final Widget body;
    if (state.isError) {
      body = TfErrorState(
        message: l10n.adminSettingsErrorMessage,
        onRetry: () => unawaited(loadInitial()),
      );
    } else if (state.isFetching || state.info == null) {
      body = const TfLoadingState();
    } else {
      body = _buildForm(context, l10n, state, state.info!);
    }

    return AdminPageFrame(title: l10n.adminNavSettings, child: body);
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l10n,
    AdminSettingsState state,
    ClubInfoModel info,
  ) {
    final enabled = !state.isSaving;
    final isDesktop = context.isDesktop;
    final isLogoBusy = ref.watch(
      imageUploadViewModelProvider(const ImageOwner.clubLogo()).select(
        (upload) => upload.isBusy,
      ),
    );

    Widget buildField(
      AdminSettingsField field, {
      required String label,
      required TextInputType keyboardType,
      String? hint,
      TextInputAction textInputAction = TextInputAction.next,
    }) => TfTextField(
      label: label,
      hint: hint,
      controller: controllerOf(field),
      focusNode: focusNodeOf(field),
      errorText: state.errors[field]?.message(l10n),
      onChanged: (_) => onFieldChanged(field),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      enabled: enabled,
    );

    final memberCountField = buildField(
      AdminSettingsField.memberCount,
      label: l10n.adminSettingsMemberCount,
      keyboardType: TextInputType.number,
    );
    final activeMemberCountField = buildField(
      AdminSettingsField.activeMemberCount,
      label: l10n.adminSettingsActiveMemberCount,
      hint: l10n.adminSettingsActiveMemberCountHint,
      keyboardType: TextInputType.number,
    );
    final projectCountField = buildField(
      AdminSettingsField.projectCount,
      label: l10n.adminSettingsProjectCount,
      keyboardType: TextInputType.number,
    );

    final statsCard = TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SectionHeader(
            title: l10n.adminSettingsStatsTitle,
            description: l10n.adminSettingsStatsDescription,
          ),
          TfGap.h16,
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: memberCountField),
                TfGap.w16,
                Expanded(child: activeMemberCountField),
                TfGap.w16,
                Expanded(child: projectCountField),
              ],
            )
          else ...[
            memberCountField,
            TfGap.h16,
            activeMemberCountField,
            TfGap.h16,
            projectCountField,
          ],
        ],
      ),
    );

    final applicationsCard = TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SectionHeader(title: l10n.adminSettingsApplicationsTitle),
          TfGap.h12,
          TfSwitch(
            label: l10n.adminSettingsApplicationOpen,
            description: l10n.adminSettingsApplicationOpenHint,
            value: isApplicationOpen,
            onChanged: enabled ? onApplicationOpenChanged : null,
          ),
        ],
      ),
    );

    final contactCard = TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SectionHeader(
            title: l10n.adminSettingsContactTitle,
            description: l10n.adminSettingsContactDescription,
          ),
          TfGap.h16,
          buildField(
            AdminSettingsField.contactEmail,
            label: l10n.adminSettingsContactEmail,
            hint: l10n.adminSettingsOptionalHint,
            keyboardType: TextInputType.emailAddress,
          ),
          TfGap.h16,
          buildField(
            AdminSettingsField.instagramUrl,
            label: l10n.adminSettingsInstagramUrl,
            hint: l10n.adminSettingsUrlHint,
            keyboardType: TextInputType.url,
          ),
          TfGap.h16,
          buildField(
            AdminSettingsField.whatsappUrl,
            label: l10n.adminSettingsWhatsappUrl,
            hint: l10n.adminSettingsUrlHint,
            keyboardType: TextInputType.url,
          ),
          TfGap.h16,
          buildField(
            AdminSettingsField.youtubeUrl,
            label: l10n.adminSettingsYoutubeUrl,
            hint: l10n.adminSettingsUrlHint,
            keyboardType: TextInputType.url,
          ),
          TfGap.h16,
          buildField(
            AdminSettingsField.linkedinUrl,
            label: l10n.adminSettingsLinkedinUrl,
            hint: l10n.adminSettingsUrlHint,
            keyboardType: TextInputType.url,
          ),
          TfGap.h16,
          buildField(
            AdminSettingsField.nsosyalUrl,
            label: l10n.adminSettingsNsosyalUrl,
            hint: l10n.adminSettingsUrlHint,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );

    return TfFormScaffold(
      submitLabel: l10n.commonSave,
      isSubmitting: state.isSaving,
      errorMessage: state.isSaveError ? l10n.commonSaveFailed : null,
      onSubmit: isLogoBusy ? null : () => unawaited(onSave()),
      onCancel: onCancel,
      children: [
        statsCard,
        applicationsCard,
        contactCard,
        TfCard(
          child: _LogoField(
            info: info,
            logoPath: state.logoPath,
            enabled: enabled,
            onChanged: ref
                .read(adminSettingsViewModelProvider.notifier)
                .setLogoPath,
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.description});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: tf.text.title.copyWith(color: colors.deep),
          ),
        ),
        if (description case final text?) ...[
          TfGap.h4,
          Text(
            text,
            style: tf.text.bodySmall.copyWith(color: colors.textMuted),
          ),
        ],
      ],
    );
  }
}

class _LogoField extends StatelessWidget {
  const _LogoField({
    required this.info,
    required this.logoPath,
    required this.enabled,
    required this.onChanged,
  });

  final ClubInfoModel info;
  final String? logoPath;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final captionStyle = tf.text.caption.copyWith(color: colors.textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TfImageUploadField(
          owner: const ImageOwner.clubLogo(),
          path: logoPath,
          label: l10n.adminSettingsLogo,
          placeholderLabel: l10n.brandName,
          aspectRatio: 1,
          circular: true,
          allowRemove: true,
          enabled: enabled,
          onChanged: onChanged,
        ),
        TfGap.h12,
        Text(l10n.adminSettingsLogoHint, style: captionStyle),
        if (info.updatedAt case final updatedAt?) ...[
          TfGap.h4,
          Text(
            l10n.adminSettingsLastUpdated(
              updatedAt.trLongDate,
              updatedAt.trTime,
            ),
            style: captionStyle,
          ),
        ],
      ],
    );
  }
}
