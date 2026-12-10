import 'package:gu_teknofest/core/constants/app_durations.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Kök ScaffoldMessenger üzerinde kısa işlem bildirimi gösterir.
void showTfSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final colors = context.tf.colors;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // Bildirim süresi token'dan gelir; Material varsayılanı da 4 saniyedir.
        // ignore: avoid_redundant_argument_values
        duration: AppDurations.snackBar,
        content: Row(
          children: [
            if (isError) ...[
              SizedBox.square(
                dimension: TfSizes.iconLg,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.danger),
                  ),
                  child: Center(
                    child: TfIcon(
                      TfIcons.error,
                      color: colors.danger,
                      size: TfSizes.iconSm,
                    ),
                  ),
                ),
              ),
              TfGap.w8,
            ],
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}
