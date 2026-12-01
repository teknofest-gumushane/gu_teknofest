import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_state.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_card.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:intl/intl.dart';

/// Hero bölümündeki cam görünümlü kulüp istatistik kartı.
///
/// Durum sırası (`CLAUDE.md` §4): hata → yükleniyor → dolu.
/// 640 px ve üstünde dört istatistik yan yana, altında 2 × 2 sıralanır.
class HeroStatsCard extends StatelessWidget {
  /// İstatistik kartını oluşturur.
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
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: TfSizes.heroStatsMaxWidth),
      child: SizedBox(
        width: double.infinity,
        child: TfCard(
          glass: true,
          child: _buildBody(context),
        ),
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

    final applicationsValue = info.isApplicationOpen
        ? l10n.heroApplicationsOpen
        : l10n.heroApplicationsClosed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: AlignmentDirectional.topEnd,
          child: _StatsBadge(label: l10n.heroStatsBadge),
        ),
        TfGap.h16,
        TfResponsiveGrid(
          mobileColumns: 2,
          tabletColumns: 4,
          desktopColumns: 4,
          spacing: TfSpacing.s16,
          reveal: false,
          children: [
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
              value: applicationsValue,
            ),
          ],
        ),
      ],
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
        color: colors.accent,
        borderRadius: TfRadius.pillAll,
      ),
      child: Padding(
        padding: TfInsets.tag,
        child: Text(
          label,
          style: tf.text.caption.copyWith(color: colors.onBrand),
        ),
      ),
    );
  }
}

class _HeroStatItem extends StatelessWidget {
  const _HeroStatItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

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
            Text(
              value,
              style: tf.text.headline.copyWith(color: colors.onBrand),
            ),
            TfGap.h4,
            Text(
              label,
              style: tf.text.bodySmall.copyWith(color: colors.onBrandMuted),
            ),
          ],
        ),
      ),
    );
  }
}
