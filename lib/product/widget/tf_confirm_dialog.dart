import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Silme gibi işlemler için onay penceresi açar.
Future<bool> showTfConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  bool isDestructive = false,
}) async {
  final result = await showTfDialog<bool>(
    context: context,
    title: title,
    builder: (dialogContext) {
      // Yanlışlıkla onaylamaya karşı açılışta odak Vazgeç'tedir.
      final cancel = TfButton(
        label: dialogContext.l10n.commonCancel,
        variant: TfButtonVariant.secondary,
        autofocus: true,
        onPressed: () => Navigator.of(dialogContext).pop(false),
      );
      final confirm = TfButton(
        label: confirmLabel,
        variant: isDestructive
            ? TfButtonVariant.danger
            : TfButtonVariant.primary,
        onPressed: () => Navigator.of(dialogContext).pop(true),
      );
      final buttons = dialogContext.isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cancel, TfGap.h8, confirm],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [cancel, TfGap.w8, confirm],
            );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: dialogContext.tf.text.body),
          TfGap.h24,
          buttons,
        ],
      );
    },
  );
  return result ?? false;
}
