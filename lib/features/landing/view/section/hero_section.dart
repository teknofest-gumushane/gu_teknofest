import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/hero_stats_card.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_breakpoints.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_dot.dart';
import 'package:gu_teknofest/product/widget/tf_horizon_glow.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_reveal.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';

/// Giriş bölümü (`docs/analiz.md` §1 "Hero"; uzay görünümü #123): ekran
/// yüksekliğinde gece gökyüzü (yıldızlar, ufuk ışıması, büyük yay), solda
/// hap rozet, büyük başlık, alt metin ve iki buton; masaüstünde sağda logo
/// yörüngesi; altta ince ayraçlı dört kulüp istatistiği.
///
/// Arka plan tam hareketlidir (D-52, #125): yıldızlar göz kırpar ve yavaşça
/// kayar (hero'da ek bir yıldız katmanı vardır), yörüngede gezegenler döner,
/// birkaç saniyede bir kayan yıldız geçer. Hareket yalnız
/// süsleme katmanlarını yeniden çizer; metin ve düğmeler yeniden kurulmaz.
/// Hareket azaltma açıkken ya da hero ekranda değilken durur.
class HeroSection extends ConsumerStatefulWidget {
  /// Bölümü oluşturur.
  const HeroSection({
    required this.onJoin,
    required this.onSectionSelected,
    super.key,
  });

  /// "Takıma Katıl" butonu (başvuru formunu açar).
  final VoidCallback onJoin;

  /// Bir bölüme kaydırma isteği ("Projeleri İncele" butonu).
  final ValueChanged<LandingSectionId> onSectionSelected;

  @override
  ConsumerState<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends ConsumerState<HeroSection> {
  // Önizlemedeki `grid-template-columns: 1.15fr .85fr` oranı.
  static const int _copyFlex = 115;
  static const int _visualFlex = 85;

  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() async {
        if (!mounted) return;
        await ref.read(clubInfoViewModelProvider.notifier).fetch();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(clubInfoViewModelProvider);
    final device = context.deviceClass;
    final minHeight = math.max(
      0,
      MediaQuery.sizeOf(context).height - TfSizes.heroHeaderAllowance,
    );
    final topPadding = switch (device) {
      TfDeviceClass.mobile => TfSpacing.s56,
      TfDeviceClass.tablet => TfSpacing.s64,
      TfDeviceClass.desktop => TfSpacing.s96,
    };
    final statsGap = switch (device) {
      TfDeviceClass.mobile => TfSpacing.s48,
      TfDeviceClass.tablet => TfSpacing.s64,
      TfDeviceClass.desktop => TfSpacing.s80,
    };

    final copy = _HeroCopy(
      onJoin: widget.onJoin,
      onBrowseProjects: () =>
          widget.onSectionSelected(LandingSectionId.projects),
    );

    return TfSectionFrame.bare(
      tone: TfSectionTone.dark,
      gradient: TfGradients.hero,
      minHeight: minHeight.toDouble(),
      alignment: Alignment.center,
      padding: EdgeInsets.only(top: topPadding, bottom: TfSpacing.s40),
      pattern: TfSectionPattern.heroStars,
      motion: TfSpaceMotion.full,
      backdrop: [
        TfDecor.heroArc.positioned(TfOrbitRings.ring()),
        const Positioned.fill(child: TfHorizonGlow()),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (device == TfDeviceClass.desktop)
            Row(
              children: [
                Expanded(flex: _copyFlex, child: copy),
                TfGap.w40,
                const Expanded(
                  flex: _visualFlex,
                  child: TfReveal(child: _HeroOrbit()),
                ),
              ],
            )
          else
            copy,
          SizedBox(height: statsGap),
          TfReveal(
            child: HeroStatsCard(
              state: state,
              onRetry: () =>
                  ref.read(clubInfoViewModelProvider.notifier).retry(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sol sütun: hap rozet, başlık, alt metin ve eylem butonları.
class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onJoin, required this.onBrowseProjects});

  final VoidCallback onJoin;
  final VoidCallback onBrowseProjects;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final isMobile = context.isMobile;
    return TfReveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeroPill(label: l10n.heroEyebrow),
          const SizedBox(height: TfSpacing.s22),
          Semantics(
            header: true,
            child: Text(
              l10n.heroTitle,
              style: tf.text.heroDisplay.copyWith(color: colors.onBrand),
            ),
          ),
          const SizedBox(height: TfSpacing.s22),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: TfSizes.proseMaxWidth),
            child: Text(
              l10n.heroSubtitle,
              style: tf.text.heroLead.copyWith(color: colors.onBrandMuted),
            ),
          ),
          TfGap.h32,
          Wrap(
            spacing: TfSpacing.s12,
            runSpacing: TfSpacing.s12,
            children: [
              TfButton(
                label: l10n.navJoin,
                onBrand: true,
                size: TfButtonSize.large,
                trailingIcon: TfIcons.arrowForward,
                glow: true,
                expand: isMobile,
                onPressed: onJoin,
              ),
              TfButton(
                label: l10n.heroSecondaryAction,
                variant: TfButtonVariant.ghost,
                onBrand: true,
                size: TfButtonSize.large,
                expand: isMobile,
                onPressed: onBrowseProjects,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Başlığın üstündeki hap rozet: kırmızı nokta + büyük harf üniversite adı.
class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bandFill,
        borderRadius: TfRadius.pillAll,
        border: Border.all(color: colors.bandLineStrong),
      ),
      child: Padding(
        padding: TfInsets.pill,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TfDot(
              size: TfSizes.pillDot,
              color: colors.accent,
              halo: colors.accentHalo,
            ),
            const SizedBox(width: TfSpacing.s10),
            Flexible(
              child: Text(
                label.trUpper(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tf.text.overline.copyWith(color: colors.onBrandMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Masaüstünde sağdaki logo yörüngesi: halkalar, gezegenler ve ortada beyaz
/// dairede logo. Süslemedir; ekran okuyucu atlar.
class _HeroOrbit extends StatelessWidget {
  const _HeroOrbit();

  @override
  Widget build(BuildContext context) {
    final colors = context.tf.colors;
    return ExcludeSemantics(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TfSizes.heroOrbitMaxSize),
          child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final core = constraints.maxWidth * TfSizes.orbitCoreFactor;
                return Stack(
                  key: const ValueKey('hero-orbit'),
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned.fill(
                      child: TfOrbitRings.hero(animated: true),
                    ),
                    SizedBox.square(
                      dimension: core,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.card,
                          shape: BoxShape.circle,
                          boxShadow: TfShadows.orbitCore,
                        ),
                        child: Center(
                          child: TfLogo(
                            size: core * TfSizes.orbitLogoFactor,
                            decorative: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
