import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Yükleniyor durumu görünümü: ortalanmış bekleme göstergesi.
///
/// Hareket azaltma tercihi (`context.tf.reduceMotion`) açıkken dönen gösterge
/// yerine sabit [TfIcons.comingSoon] ikonu çizilir. Ekran okuyucu etiketi
/// [label] verilmezse `context.l10n.commonLoading` olur.
class TfLoadingState extends StatelessWidget {
  /// Yükleniyor görünümü oluşturur.
  const TfLoadingState({this.label, this.onBrand = false, super.key});

  /// Ekran okuyucu etiketi; `null` ise `context.l10n.commonLoading`.
  final String? label;

  /// Koyu (marka) zemin üstünde mi.
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final semanticLabel = label ?? context.l10n.commonLoading;
    final indicatorColor = onBrand ? colors.onBrand : colors.primary;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: TfSizes.stateMaxWidth),
        child: Padding(
          padding: TfInsets.all24,
          child: Semantics(
            container: true,
            liveRegion: true,
            label: semanticLabel,
            child: ExcludeSemantics(
              child: tf.reduceMotion
                  ? TfIcon(
                      TfIcons.comingSoon,
                      size: TfSizes.iconXl,
                      color: indicatorColor,
                    )
                  : SizedBox.square(
                      dimension: TfSizes.spinner,
                      child: CircularProgressIndicator(
                        strokeWidth: TfSizes.spinnerStroke,
                        color: indicatorColor,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
