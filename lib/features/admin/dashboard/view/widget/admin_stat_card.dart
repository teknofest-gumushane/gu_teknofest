import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';

/// Admin panosundaki tek özet istatistik kartı.
///
/// Ekran okuyucu kartı `adminStatSemantics(label, value)` biçiminde tek parça
/// okur.
class AdminStatCard extends StatelessWidget {
  /// İstatistik kartını oluşturur.
  const AdminStatCard({
    required this.label,
    required this.value,
    super.key,
  });

  /// Kartın altındaki açıklayıcı etiket.
  final String label;

  /// Gösterilen biçimlenmiş sayı ya da durum metni.
  final String value;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    return Semantics(
      container: true,
      label: l10n.adminStatSemantics(label, value),
      child: ExcludeSemantics(
        child: TfCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: tf.text.headline.copyWith(color: colors.deep),
              ),
              TfGap.h8,
              Text(
                label,
                style: tf.text.bodySmall.copyWith(color: colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
