import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_state.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_breakpoints.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_dot.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:intl/intl.dart';

/// Hero bölümünün altındaki kulüp istatistikleri: üstte ince bir çizgi,
/// "Güncel" rozeti ve ince ayraçlarla ayrılmış dört büyük rakam.
///
/// Durum sırası (`CLAUDE.md` §4): hata → yükleniyor → dolu. 640 px ve üstünde
/// dört istatistik tek satırda, altında 2 × 2 sıralanır.
class HeroStatsCard extends StatelessWidget {
  /// İstatistik satırını oluşturur.
  const HeroStatsCard({
    required this.state,
    required this.onRetry,
    super.key,
  });

  static final NumberFormat _numberFormat = NumberFormat.decimalPattern('tr');

  /// Kulüp bilgisi okuma ve veri durumu.
  final ClubInfoState state;

  /// Hata durumunda "Tekrar dene" düğmesi için geri çağırım.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.tf.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.bandLine)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: TfSpacing.s22),
        child: SizedBox(width: double.infinity, child: _buildBody(context)),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = context.l10n;
    if (state.isError) {
      return TfErrorState(
        onBrand: true,
        message: l10n.heroStatsError,
        onRetry: onRetry,
      );
    }
    final info = state.info;
    if (state.isFetching || info == null) {
      return const TfLoadingState(onBrand: true);
    }

    final stats = [
      _HeroStatItem(
        label: l10n.heroStatMembers,
        value: _numberFormat.format(info.memberCount),
      ),
      _HeroStatItem(
        label: l10n.heroStatActiveMembers,
        value: _numberFormat.format(info.activeMemberCount),
      ),
      _HeroStatItem(
        label: l10n.heroStatProjects,
        value: _numberFormat.format(info.projectCount),
      ),
      _HeroStatItem(
        label: l10n.heroStatApplications,
        value: info.isApplicationOpen
            ? l10n.heroApplicationsOpen
            : l10n.heroApplicationsClosed,
        live: info.isApplicationOpen,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatsBadge(label: l10n.heroStatsBadge),
        const SizedBox(height: TfSpacing.s22),
        if (context.isMobile) ...[
          _StatsRow(stats: stats.sublist(0, 2)),
          TfGap.h24,
          _StatsRow(stats: stats.sublist(2)),
        ] else
          _StatsRow(stats: stats),
      ],
    );
  }
}

/// Bir satırdaki istatistikler: ilki sola yaslı, diğerlerinin solunda ince
/// ayraç çizgisi.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final List<_HeroStatItem> stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.tf.colors;
    final gutter = switch (context.deviceClass) {
      TfDeviceClass.mobile => TfSpacing.s20,
      TfDeviceClass.tablet => TfSpacing.s16,
      TfDeviceClass.desktop => TfSpacing.s24,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < stats.length; i++)
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: i == 0
                      ? null
                      : Border(left: BorderSide(color: colors.bandLine)),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: i == 0 ? 0 : gutter,
                    end: i == stats.length - 1 ? 0 : gutter,
                    top: TfSpacing.s4,
                    bottom: TfSpacing.s4,
                  ),
                  child: stats[i],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatsBadge extends StatelessWidget {
  const _StatsBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bandHover,
        borderRadius: TfRadius.pillAll,
        border: Border.all(color: colors.bandLine),
      ),
      child: Padding(
        padding: TfInsets.badge,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TfDot(size: TfSizes.badgeDot, color: colors.accent),
            TfGap.w8,
            Text(
              label.trUpper(),
              style: tf.text.overline.copyWith(color: colors.onBrand),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatItem extends StatelessWidget {
  const _HeroStatItem({
    required this.label,
    required this.value,
    this.live = false,
  });

  final String label;
  final String value;

  /// Değerin önünde yeşil "canlı" noktası (başvurular açık).
  final bool live;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return Semantics(
      container: true,
      label: context.l10n.heroStatSemantics(label, value),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Uzun değer (ör. "Kapalı") dar sütunda taşmak yerine küçülür.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (live) ...[
                    TfDot(
                      key: const ValueKey('hero-stat-live-dot'),
                      size: TfSizes.liveDot,
                      color: colors.success,
                      halo: colors.successHalo,
                    ),
                    const SizedBox(width: TfSpacing.s10),
                  ],
                  Text(
                    value,
                    maxLines: 1,
                    style: tf.text.statNumber.copyWith(color: colors.onBrand),
                  ),
                ],
              ),
            ),
            TfGap.h12,
            Text(
              label.trUpper(),
              style: tf.text.overline.copyWith(color: colors.onBrandSubtle),
            ),
          ],
        ),
      ),
    );
  }
}
