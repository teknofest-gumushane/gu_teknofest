import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/about_checklist_card.dart';
import 'package:gu_teknofest/features/landing/view/widget/about_step_card.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_dashed.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:gu_teknofest/product/widget/tf_reveal.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';

/// Hakkımızda bölümü (`docs/analiz.md` §1 "Hakkımızda"), uzay görünümünde
/// (#123) açık zeminde: "01 ── HAKKIMIZDA" başlığı; solda iki paragraf, sağda
/// koyu yıldızlı kartta beş maddelik onay listesi (1024 px altında alt alta);
/// altta dört kart numaralı adım dizisi (01 → 04), masaüstünde kesikli
/// bağlantı çizgisiyle. Arkada nokta deseni ve büyük bir yörünge halkası.
/// İçerik sabittir, ARB'den gelir.
class AboutSection extends ConsumerWidget {
  /// Bölümü oluşturur.
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final bullets = [
      l10n.aboutBullet1,
      l10n.aboutBullet2,
      l10n.aboutBullet3,
      l10n.aboutBullet4,
      l10n.aboutBullet5,
    ];

    final steps = [
      (
        icon: TfIcons.group,
        title: l10n.aboutCard1Title,
        body: l10n.aboutCard1Body,
      ),
      (
        icon: TfIcons.rocket,
        title: l10n.aboutCard2Title,
        body: l10n.aboutCard2Body,
      ),
      (
        icon: TfIcons.school,
        title: l10n.aboutCard3Title,
        body: l10n.aboutCard3Body,
      ),
      (
        icon: TfIcons.trophy,
        title: l10n.aboutCard4Title,
        body: l10n.aboutCard4Body,
      ),
    ];

    final isDesktop = context.isDesktop;

    return TfSectionFrame(
      eyebrow: l10n.aboutEyebrow,
      title: l10n.aboutTitle,
      tone: TfSectionTone.surface,
      number: LandingSectionId.about.number,
      backdrop: [
        TfDecor.aboutDots.positioned(const TfDotPattern()),
        TfDecor.aboutRing.positioned(TfOrbitRings.ring(onLight: true)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AboutIntro(bullets: bullets),
          // CSS `clamp(40px, 5vw, 64px)` karşılığı.
          if (isDesktop) TfGap.h64 else TfGap.h40,
          Stack(
            children: [
              if (isDesktop)
                // Kesikli bağlantı çizgisi: iki yandan kutu genişliğinin
                // %6'sı kadar içeride biter; kartlar üstüne çizildiği için
                // yalnız kart aralarında görünür.
                const Positioned.fill(
                  child: TfDashedLine(
                    key: ValueKey('about-steps-connector'),
                    top: AboutStepCard.connectorTop,
                    insetFactor: TfDecor.stepConnectorInsetFactor,
                  ),
                ),
              TfResponsiveGrid(
                desktopColumns: 4,
                spacing: isDesktop ? TfSpacing.s20 : TfSpacing.s16,
                children: [
                  for (var i = 0; i < steps.length; i++)
                    AboutStepCard(
                      icon: steps[i].icon,
                      number: TfSectionFrame.formatNumber(i + 1),
                      title: steps[i].title,
                      body: steps[i].body,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Paragraflar ve onay listesi kartı: masaüstünde yan yana (1.1fr / .9fr),
/// daha dar ekranda alt alta.
class _AboutIntro extends StatelessWidget {
  const _AboutIntro({required this.bullets});

  final List<String> bullets;

  static const int _copyFlex = 11;
  static const int _cardFlex = 9;

  @override
  Widget build(BuildContext context) {
    const copy = TfReveal(child: _AboutCopy());
    final card = TfReveal(child: AboutChecklistCard(items: bullets));
    if (!context.isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [copy, TfGap.h32, card],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(flex: _copyFlex, child: copy),
        const SizedBox(width: TfSpacing.s56),
        Expanded(flex: _cardFlex, child: card),
      ],
    );
  }
}

class _AboutCopy extends StatelessWidget {
  const _AboutCopy();

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aboutParagraph1,
          style: tf.text.lead.copyWith(color: colors.text),
        ),
        const SizedBox(height: TfSpacing.s18),
        Text(
          l10n.aboutParagraph2,
          style: tf.text.body.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}
