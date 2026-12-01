import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/hero_stats_card.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';

/// Giriş bölümü: gradyan zemin, başlık, iki eylem butonu ve kulüp istatistik
/// kartı (`docs/analiz.md` §1 "Hero").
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
    final l10n = context.l10n;
    final state = ref.watch(clubInfoViewModelProvider);
    final isMobile = context.isMobile;
    return TfSectionFrame(
      eyebrow: l10n.heroEyebrow,
      title: l10n.heroTitle,
      subtitle: l10n.heroSubtitle,
      decoration: BoxDecoration(gradient: TfGradients.hero),
      onBrand: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: TfSpacing.s12,
            runSpacing: TfSpacing.s12,
            children: [
              TfButton(
                label: l10n.navJoin,
                onBrand: true,
                expand: isMobile,
                onPressed: widget.onJoin,
              ),
              TfButton(
                label: l10n.heroSecondaryAction,
                variant: TfButtonVariant.secondary,
                onBrand: true,
                expand: isMobile,
                onPressed: () =>
                    widget.onSectionSelected(LandingSectionId.projects),
              ),
            ],
          ),
          TfGap.h32,
          HeroStatsCard(
            state: state,
            onRetry: () => ref.read(clubInfoViewModelProvider.notifier).retry(),
          ),
        ],
      ),
    );
  }
}
