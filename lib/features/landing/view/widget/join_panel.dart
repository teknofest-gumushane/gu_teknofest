import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/mixin/external_link_mixin.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dot.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';

/// Ekibimiz bölümünün altındaki koyu gradyanlı katılım paneli (#123).
///
/// Solda başlık ve başvuru durumu (açık: yeşil, kapalı: kırmızı nokta),
/// sağda iletişim e-postası ve "Ekibe Katıl" butonu. Dar ekranda sağ blok
/// başlığın altına iner. Arkada seyrek yıldızlar ve sağ üstte iki yörünge
/// halkası vardır (süs; dokunmayı geçirir, ekran okuyucudan gizlidir).
/// Yıldızlar yalnız sakin göz kırpar (D-52, [TfSpaceMotion.twinkle]):
/// halkalar durağan; panel ekrandan çıkınca ya da hareket azaltma açıkken
/// durur.
class JoinPanel extends StatelessWidget {
  /// Katılım paneli oluşturur.
  const JoinPanel({
    required this.onJoin,
    this.email = '',
    this.isApplicationOpen,
    super.key,
  });

  /// "Ekibe Katıl" butonu (başvuru penceresini açar).
  final VoidCallback onJoin;

  /// İletişim e-posta adresi; boşsa e-posta bağlantısı gizlenir.
  final String email;

  /// Başvurular açık mı; `null` ise (kulüp bilgisi yok) durum satırı gizlenir.
  final bool? isApplicationOpen;

  /// Panelin iç boşluğu (önizleme: `clamp(24px, 4vw, 40px)`).
  static double paddingOf(BuildContext context) => context.isDesktop
      ? TfSpacing.s40
      : context.isTablet
      ? TfSpacing.s32
      : TfSpacing.s24;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final address = email.trim();
    final mailUri = ExternalLinks.mail(address);
    final isOpen = isApplicationOpen;

    final heading = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.teamJoinPanelTitle,
            style: tf.text.panelTitle.copyWith(color: colors.onBrand),
          ),
        ),
        if (isOpen != null) ...[
          TfGap.h12,
          Row(
            key: const ValueKey('join-panel-status'),
            mainAxisSize: MainAxisSize.min,
            children: [
              TfDot(
                key: const ValueKey('join-panel-status-dot'),
                size: TfSizes.pillDot,
                color: isOpen ? colors.success : colors.accent,
                halo: isOpen ? colors.successHalo : colors.accentHalo,
              ),
              const SizedBox(width: TfSpacing.s10),
              Flexible(
                child: Text(
                  isOpen
                      ? l10n.teamApplicationsOpen
                      : l10n.teamApplicationsClosed,
                  style: tf.text.label.copyWith(color: colors.onBrandMuted),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    final actions = Wrap(
      spacing: TfSpacing.s24,
      runSpacing: TfSpacing.s12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (mailUri != null)
          TfExternalLink(
            label: address,
            uri: mailUri,
            icon: TfIcons.email,
            onBrand: true,
          ),
        TfButton(
          label: l10n.teamJoin,
          onPressed: onJoin,
          variant: TfButtonVariant.light,
          size: TfButtonSize.large,
          trailingIcon: TfIcons.arrowForward,
          onBrand: true,
        ),
      ],
    );

    return TfSpaceBackdrop(
      motion: TfSpaceMotion.twinkle,
      child: _buildSurface(context, heading, actions),
    );
  }

  Widget _buildSurface(BuildContext context, Widget heading, Widget actions) {
    return DecoratedBox(
      key: const ValueKey('join-panel-surface'),
      decoration: BoxDecoration(
        borderRadius: TfRadius.xlAll,
        gradient: TfGradients.joinPanel,
        boxShadow: TfShadows.joinPanel,
      ),
      child: ClipRRect(
        borderRadius: TfRadius.xlAll,
        child: Stack(
          children: [
            const Positioned.fill(
              child: TfStarField(
                density: TfStarDensity.sparse,
                seed: 5,
                animated: true,
              ),
            ),
            TfDecor.joinRingOuter.positioned(
              TfOrbitRings.ring(tone: TfOrbitTone.line),
            ),
            TfDecor.joinRingInner.positioned(
              TfOrbitRings.ring(dashed: true, tone: TfOrbitTone.line),
            ),
            Padding(
              padding: EdgeInsets.all(paddingOf(context)),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: TfSpacing.s24,
                  runSpacing: TfSpacing.s24,
                  children: [heading, actions],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
