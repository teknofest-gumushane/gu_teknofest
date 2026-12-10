import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_state.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_state.dart';
import 'package:gu_teknofest/features/landing/provider/join_form_view_model.dart';
import 'package:gu_teknofest/features/landing/view/mixin/join_form_mixin.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/form/form_field_error_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_checkbox.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Takıma Katıl başvuru formu penceresinin gövdesi.
///
/// `showTfDialog` içinde açılır. Kulüp bilgisini okur; başvurular kapalıysa
/// bilgi gösterir, açıksa yedi alanlı başvuru formunu veya başarı görünümünü
/// çizer. Gönderim sürerken `PopScope` ile pencerenin kapanmasını engeller.
class JoinFormDialog extends ConsumerStatefulWidget {
  /// Başvuru formu pencere gövdesini oluşturur.
  const JoinFormDialog({super.key});

  @override
  ConsumerState<JoinFormDialog> createState() => _JoinFormDialogState();
}

class _JoinFormDialogState extends ConsumerState<JoinFormDialog>
    with JoinFormMixin {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final clubState = ref.watch(clubInfoViewModelProvider);
    final formState = ref.watch(joinFormViewModelProvider);

    return PopScope(
      canPop: !formState.isSubmitting,
      child: _buildBody(context, l10n, clubState, formState),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ClubInfoState clubState,
    JoinFormState formState,
  ) {
    if (clubState.isError && clubState.info == null) {
      return TfErrorState(
        onRetry: () =>
            unawaited(ref.read(clubInfoViewModelProvider.notifier).retry()),
      );
    }
    final isOpen = clubState.isApplicationOpen;
    if (isOpen == null) {
      return const TfLoadingState();
    }
    if (!isOpen) {
      return TfEmptyState(title: l10n.joinFormClosedTitle);
    }
    if (formState.isSubmitted) {
      return _JoinFormSuccess(onClose: () => Navigator.of(context).pop());
    }
    return _buildForm(context, l10n, formState);
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l10n,
    JoinFormState state,
  ) {
    final tf = context.tf;
    final colors = tf.colors;
    final isMobile = context.isMobile;
    final enabled = !state.isSubmitting;

    Widget buildField(
      JoinFormField field, {
      required String label,
      String? hint,
      TextInputType? keyboardType,
      TextInputAction? textInputAction = TextInputAction.next,
      Iterable<String>? autofillHints,
      int maxLines = 1,
    }) => TfTextField(
      label: label,
      hint: hint,
      controller: controllerOf(field),
      focusNode: focusNodeOf(field),
      errorText: state.errors[field]?.message(l10n),
      onChanged: (_) => onFieldChanged(field),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      maxLines: maxLines,
      enabled: enabled,
    );

    final firstName = buildField(
      JoinFormField.firstName,
      label: l10n.joinFormFirstName,
      autofillHints: const [AutofillHints.givenName],
    );
    final lastName = buildField(
      JoinFormField.lastName,
      label: l10n.joinFormLastName,
      autofillHints: const [AutofillHints.familyName],
    );
    final classYear = buildField(
      JoinFormField.classYear,
      label: l10n.joinFormClassYear,
      hint: l10n.joinFormClassYearHint,
    );
    final department = buildField(
      JoinFormField.department,
      label: l10n.joinFormDepartment,
      hint: l10n.joinFormDepartmentHint,
    );
    final email = buildField(
      JoinFormField.email,
      label: l10n.joinFormEmail,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
    );
    final phone = buildField(
      JoinFormField.phone,
      label: l10n.joinFormPhone,
      hint: l10n.joinFormPhoneHint,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
    );
    final about = buildField(
      JoinFormField.about,
      label: l10n.joinFormAbout,
      textInputAction: null,
      maxLines: 4,
    );

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.isError) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.joinFormErrorMessage,
                style: tf.text.bodySmall.copyWith(color: colors.danger),
              ),
            ),
            TfGap.h16,
          ],
          _FieldPair(first: firstName, second: lastName, stacked: isMobile),
          TfGap.h16,
          _FieldPair(first: classYear, second: department, stacked: isMobile),
          TfGap.h16,
          email,
          TfGap.h16,
          phone,
          TfGap.h16,
          about,
          TfGap.h16,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TfButton(
              variant: TfButtonVariant.secondary,
              label: l10n.kvkkNoticeOpen,
              expand: isMobile,
              onPressed: enabled ? () => _openKvkkNotice(context) : null,
            ),
          ),
          TfGap.h12,
          TfCheckbox(
            label: l10n.kvkkConsentLabel,
            value: kvkkConsent,
            onChanged: enabled ? onConsentChanged : null,
            focusNode: focusNodeOf(JoinFormField.kvkkConsent),
            errorText: state.errors.containsKey(JoinFormField.kvkkConsent)
                ? l10n.kvkkConsentRequired
                : null,
          ),
          TfGap.h24,
          TfButton(
            label: l10n.joinFormSubmit,
            isLoading: state.isSubmitting,
            expand: true,
            onPressed: () => unawaited(onSubmit()),
          ),
        ],
      ),
    );
  }

  void _openKvkkNotice(BuildContext context) {
    final l10n = context.l10n;
    unawaited(
      showTfDialog<void>(
        context: context,
        title: l10n.kvkkNoticeTitle,
        builder: (dialogContext) => _KvkkNoticeBody(
          onClose: () => Navigator.of(dialogContext).pop(),
        ),
      ),
    );
  }
}

class _FieldPair extends StatelessWidget {
  const _FieldPair({
    required this.first,
    required this.second,
    required this.stacked,
  });

  final Widget first;
  final Widget second;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [first, TfGap.h16, second],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        TfGap.w16,
        Expanded(child: second),
      ],
    );
  }
}

class _JoinFormSuccess extends StatelessWidget {
  const _JoinFormSuccess({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    return Padding(
      padding: TfInsets.all16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.joinFormSuccessTitle,
              textAlign: TextAlign.center,
              style: tf.text.title.copyWith(color: colors.deep),
            ),
          ),
          TfGap.h8,
          Text(
            l10n.joinFormSuccessBody,
            textAlign: TextAlign.center,
            style: tf.text.bodySmall.copyWith(color: colors.textMuted),
          ),
          TfGap.h24,
          TfButton(label: l10n.commonClose, onPressed: onClose),
        ],
      ),
    );
  }
}

class _KvkkNoticeBody extends StatelessWidget {
  const _KvkkNoticeBody({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.kvkkNoticeBody,
          style: tf.text.body.copyWith(color: colors.text),
        ),
        TfGap.h24,
        TfButton(label: l10n.commonClose, onPressed: onClose),
      ],
    );
  }
}
