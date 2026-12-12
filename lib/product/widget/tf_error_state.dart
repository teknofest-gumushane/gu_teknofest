import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';

/// Hata durumu görünümü: ortalanmış ikon, mesaj ve isteğe bağlı "Tekrar dene"
/// butonu.
///
/// [message] verilmezse `context.l10n.commonErrorMessage` gösterilir.
/// [onRetry] verilmezse buton çizilmez. [onBrand] koyu bant / gradyan zemin içindir.
class TfErrorState extends StatelessWidget {
  /// Hata görünümü oluşturur.
  const TfErrorState({
    this.message,
    this.onRetry,
    this.onBrand = false,
    super.key,
  });

  /// Gösterilecek hata mesajı; `null` ise varsayılan ARB metni kullanılır.
  final String? message;

  /// "Tekrar dene" butonunun geri çağrısı; `null` ise buton çizilmez.
  final VoidCallback? onRetry;

  /// Koyu (marka) zemin üstünde mi.
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final text = message ?? l10n.commonErrorMessage;
    final retry = onRetry;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: TfSizes.stateMaxWidth),
        child: Padding(
          padding: TfInsets.all24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TfIcon(
                TfIcons.error,
                size: TfSizes.iconXl,
                color: onBrand ? colors.onBrand : colors.danger,
              ),
              TfGap.h16,
              Semantics(
                liveRegion: true,
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: tf.text.body.copyWith(
                    color: onBrand ? colors.onBrand : colors.textMuted,
                  ),
                ),
              ),
              if (retry != null) ...[
                TfGap.h16,
                TfButton(
                  label: l10n.commonRetry,
                  onPressed: retry,
                  onBrand: onBrand,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
