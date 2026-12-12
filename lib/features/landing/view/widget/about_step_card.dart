import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';

/// Hakkımızda bölümündeki numaralı adım kartı (uzay görünümü, #123): solda
/// gradyanlı ikon karosu, sağda soluk adım numarası ("01"), altında başlık ve
/// açıklama.
///
/// Kart tıklanamaz; fare ile üzerine gelince [TfSizes.cardLift] kadar
/// yükselir, kenarlığı koyulaşır ve yumuşak gölge alır (hareket azaltma
/// tercihinde geçiş anlıktır). Numara ve ikon ekran okuyucudan gizlidir;
/// başlık başlık (`header`) olarak bildirilir.
class AboutStepCard extends ConsumerStatefulWidget {
  /// Kartı oluşturur.
  const AboutStepCard({
    required this.icon,
    required this.number,
    required this.title,
    required this.body,
    super.key,
  });

  /// İkon karosundaki ikon.
  final TfIconData icon;

  /// Adım numarası, yazılmış hâliyle ("01").
  final String number;

  /// Adım başlığı.
  final String title;

  /// Adım açıklaması.
  final String body;

  /// Masaüstünde kartların arkasından geçen kesikli bağlantı çizgisinin
  /// üstten uzaklığı: kart iç boşluğu + ikon karosunun yarısı (çizgi ikon
  /// karolarının ortası hizasındadır).
  static const double connectorTop = TfSpacing.s24 + TfSizes.stepIcon / 2;

  @override
  ConsumerState<AboutStepCard> createState() => _AboutStepCardState();
}

class _AboutStepCardState extends ConsumerState<AboutStepCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: tf.duration(TfMotion.base),
        curve: TfMotion.standard,
        transform: Matrix4.translationValues(
          0,
          _hovered ? -TfSizes.cardLift : 0,
          0,
        ),
        padding: TfInsets.all24,
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: TfRadius.lgAll,
          border: Border.all(
            color: _hovered ? colors.borderLightHover : colors.borderLight,
          ),
          boxShadow: _hovered ? TfShadows.soft : const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StepIcon(icon: widget.icon),
                ExcludeSemantics(
                  child: Text(
                    widget.number,
                    style: tf.text.eyebrowNumber.copyWith(
                      color: colors.textSubtle,
                    ),
                  ),
                ),
              ],
            ),
            TfGap.h20,
            Semantics(
              header: true,
              child: Text(
                widget.title,
                style: tf.text.title.copyWith(color: colors.deep),
              ),
            ),
            TfGap.h8,
            Text(
              widget.body,
              style: tf.text.bodySmall.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.icon});

  final TfIconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: TfSizes.stepIcon,
      height: TfSizes.stepIcon,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: TfGradients.stepIcon,
        borderRadius: TfRadius.iconTileAll,
        boxShadow: TfShadows.stepIcon,
      ),
      child: TfIcon(
        icon,
        size: TfSizes.stepIconGlyph,
        color: context.tf.colors.onBrand,
      ),
    );
  }
}
