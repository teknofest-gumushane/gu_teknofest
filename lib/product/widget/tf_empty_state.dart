import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';

/// Boş durum görünümü: ortalanmış ikon, başlık, isteğe bağlı açıklama ve
/// isteğe bağlı eylem butonu.
///
/// Eylem butonu yalnızca [actionLabel] ve [onAction] birlikte verildiğinde
/// çizilir. [onBrand] koyu bant / gradyan zemin içindir.
class TfEmptyState extends StatelessWidget {
  /// Boş durum görünümü oluşturur.
  const TfEmptyState({
    required this.title,
    this.description,
    this.icon = TfIcons.empty,
    this.actionLabel,
    this.onAction,
    this.onBrand = false,
    super.key,
  });

  /// Durum başlığı.
  final String title;

  /// İsteğe bağlı açıklama satırı.
  final String? description;

  /// Gösterilecek ikon; varsayılan [TfIcons.empty].
  final TfIconData icon;

  /// İsteğe bağlı eylem butonunun etiketi ([onAction] ile birlikte kullanılır).
  final String? actionLabel;

  /// İsteğe bağlı eylem butonunun geri çağrısı ([actionLabel] ile birlikte).
  final VoidCallback? onAction;

  /// Koyu (marka) zemin üstünde mi.
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final desc = description;
    final label = actionLabel;
    final action = onAction;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: TfSizes.stateMaxWidth),
        child: Padding(
          padding: TfInsets.all24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TfIcon(
                icon,
                size: TfSizes.iconXl,
                color: onBrand ? colors.onBrand : colors.primary,
              ),
              TfGap.h16,
              Text(
                title,
                textAlign: TextAlign.center,
                style: tf.text.title.copyWith(
                  color: onBrand ? colors.onBrand : colors.deep,
                ),
              ),
              if (desc != null && desc.isNotEmpty) ...[
                TfGap.h8,
                Text(
                  desc,
                  textAlign: TextAlign.center,
                  style: tf.text.bodySmall.copyWith(
                    color: onBrand ? colors.onBrandMuted : colors.textMuted,
                  ),
                ),
              ],
              if (label != null && label.isNotEmpty && action != null) ...[
                TfGap.h16,
                TfButton(label: label, onPressed: action, onBrand: onBrand),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
