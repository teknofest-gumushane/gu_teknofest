import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';

/// Hakkımızda bölümü: iki paragraf, beş maddelik onay listesi ve dört ikonlu
/// kart (`docs/analiz.md` §1 "Hakkımızda"). İçerik sabittir, ARB'den gelir.
class AboutSection extends ConsumerWidget {
  /// Bölümü oluşturur.
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    final bullets = [
      l10n.aboutBullet1,
      l10n.aboutBullet2,
      l10n.aboutBullet3,
      l10n.aboutBullet4,
      l10n.aboutBullet5,
    ];

    final cards = [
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

    return TfSectionFrame(
      eyebrow: l10n.aboutEyebrow,
      title: l10n.aboutTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: TfSizes.proseMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aboutParagraph1,
                  style: tf.text.bodyLarge.copyWith(color: colors.textMuted),
                ),
                TfGap.h16,
                Text(
                  l10n.aboutParagraph2,
                  style: tf.text.bodyLarge.copyWith(color: colors.textMuted),
                ),
                TfGap.h32,
                for (var i = 0; i < bullets.length; i++) ...[
                  if (i > 0) TfGap.h12,
                  _AboutBullet(text: bullets[i]),
                ],
              ],
            ),
          ),
          TfGap.h48,
          TfResponsiveGrid(
            desktopColumns: 4,
            children: [
              for (final card in cards)
                _AboutCard(
                  icon: card.icon,
                  title: card.title,
                  body: card.body,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutBullet extends StatelessWidget {
  const _AboutBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: TfSpacing.s2),
          child: TfIcon(TfIcons.check, color: colors.primary),
        ),
        TfGap.w12,
        Expanded(
          child: Text(
            text,
            style: tf.text.body.copyWith(color: colors.text),
          ),
        ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final TfIconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TfIcon(icon, size: TfSizes.iconXl, color: colors.primary),
          TfGap.h16,
          Text(
            title,
            style: tf.text.title.copyWith(color: colors.deep),
          ),
          TfGap.h8,
          Text(
            body,
            style: tf.text.bodySmall.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}
