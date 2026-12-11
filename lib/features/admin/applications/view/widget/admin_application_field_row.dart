import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';

/// Başvuru ayrıntı sayfasında tek etiket / değer çiftini gösterir.
///
/// 640 px ve üstünde etiket solda (en çok üçte bir genişlik), değer sağda;
/// altında alt alta yerleşir. Ekran okuyucu çifti tek parça okur.
class AdminApplicationFieldRow extends StatelessWidget {
  /// Alan satırını oluşturur.
  const AdminApplicationFieldRow({
    required this.label,
    required this.value,
    super.key,
  });

  /// Alanın etiketi.
  final String label;

  /// Alanın düz metin değeri.
  final String value;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    final labelText = Text(
      label,
      style: tf.text.label.copyWith(color: colors.textMuted),
    );
    final valueText = Text(
      value,
      style: tf.text.body.copyWith(color: colors.text),
    );

    final content = context.isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              labelText,
              TfGap.h4,
              valueText,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: labelText),
              TfGap.w16,
              Expanded(flex: 2, child: valueText),
            ],
          );

    return Semantics(
      container: true,
      label: l10n.adminApplicationFieldSemantics(label, value),
      child: ExcludeSemantics(child: content),
    );
  }
}
