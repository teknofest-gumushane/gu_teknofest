import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';

/// Hakkımızda bölümündeki koyu "yıldızlı" onay listesi kartı (uzay görünümü,
/// #123): deep → brandDark gradyanı, seyrek yıldızlar, sağ üst köşede bir
/// yörünge halkası ve ince çizgilerle ayrılmış maddeler. Her maddenin önünde
/// haleli mavi bir onay dairesi vardır.
///
/// Kart tıklanamaz; süslemeler ve onay ikonları ekran okuyucudan gizlidir,
/// yalnız madde metinleri okunur.
class AboutChecklistCard extends StatelessWidget {
  /// Kartı oluşturur.
  const AboutChecklistCard({required this.items, super.key});

  /// Liste maddeleri, sırasıyla.
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    // CSS `clamp(20px, 3vw, 32px)` karşılığı.
    final padding = context.isDesktop
        ? TfSpacing.s32
        : context.isTablet
        ? TfSpacing.s24
        : TfSpacing.s20;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: TfGradients.listCard,
        borderRadius: TfRadius.xlAll,
        boxShadow: TfShadows.listCard,
      ),
      child: ClipRRect(
        borderRadius: TfRadius.xlAll,
        child: Stack(
          children: [
            const Positioned.fill(
              child: TfStarField(density: TfStarDensity.sparse, seed: 1),
            ),
            TfDecor.listCardRing.positioned(
              TfOrbitRings.ring(tone: TfOrbitTone.line),
            ),
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++)
                    _ChecklistItem(
                      text: items[i],
                      isFirst: i == 0,
                      isLast: i == items.length - 1,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({
    required this.text,
    required this.isFirst,
    required this.isLast,
  });

  final String text;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return Container(
      padding: EdgeInsets.only(
        top: isFirst ? 0 : TfSpacing.s14,
        bottom: isLast ? 0 : TfSpacing.s14,
      ),
      decoration: isFirst
          ? null
          : BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.bandLine),
              ),
            ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: TfSizes.checkIcon,
            height: TfSizes.checkIcon,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
              boxShadow: TfShadows.halo(colors.primaryHalo),
            ),
            child: TfIcon(
              TfIcons.check,
              size: TfSizes.iconSmMd,
              color: colors.onBrand,
            ),
          ),
          const SizedBox(width: TfSpacing.s14),
          Expanded(
            child: Text(
              text,
              style: tf.text.bodyMedium.copyWith(color: colors.onBrandMuted),
            ),
          ),
        ],
      ),
    );
  }
}
