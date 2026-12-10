import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:material_ui/material_ui.dart';

/// Admin form sayfalarının ortak hata, içerik ve eylem düzeni.
class TfFormScaffold extends StatelessWidget {
  const TfFormScaffold({
    required this.children,
    required this.onSubmit,
    required this.onCancel,
    this.submitLabel,
    this.isSubmitting = false,
    this.errorMessage,
    super.key,
  });

  final List<Widget> children;
  final VoidCallback? onSubmit;
  final VoidCallback onCancel;
  final String? submitLabel;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final hasError = errorMessage?.isNotEmpty ?? false;
    final cancel = TfButton(
      label: context.l10n.commonCancel,
      variant: TfButtonVariant.secondary,
      onPressed: isSubmitting ? null : onCancel,
      expand: context.isMobile,
    );
    final submit = TfButton(
      label: submitLabel ?? context.l10n.commonSave,
      onPressed: onSubmit,
      isLoading: isSubmitting,
      expand: context.isMobile,
    );
    final actions = context.isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [submit, TfGap.h8, cancel],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [cancel, TfGap.w8, submit],
          );

    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: TfSizes.formMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasError) ...[
              Semantics(
                liveRegion: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.danger),
                    borderRadius: TfRadius.mdAll,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(TfSpacing.s12),
                    child: Text(
                      errorMessage!,
                      style: tf.text.body.copyWith(color: colors.danger),
                    ),
                  ),
                ),
              ),
              TfGap.h16,
            ],
            for (var index = 0; index < children.length; index++) ...[
              children[index],
              if (index < children.length - 1) TfGap.h16,
            ],
            TfGap.h24,
            actions,
          ],
        ),
      ),
    );
  }
}
