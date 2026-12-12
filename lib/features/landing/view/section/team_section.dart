import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/provider/team_state.dart';
import 'package:gu_teknofest/features/landing/provider/team_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/join_panel.dart';
import 'package:gu_teknofest/features/landing/view/widget/member_card.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:tf_data/tf_data.dart';

/// Ekibimiz bölümü (açık zemin, #123): ortalanmış profil kartları ve altında
/// koyu katılım paneli (başvuru durumu, iletişim e-postası, "Ekibe Katıl").
class TeamSection extends ConsumerStatefulWidget {
  /// Ekibimiz bölümünü oluşturur.
  const TeamSection({
    required this.onJoin,
    this.contactEmail,
    super.key,
  });

  /// "Ekibe Katıl" butonu (başvuru formunu açar).
  final VoidCallback onJoin;

  /// İletişim e-posta adresi; `null` ise kulüp bilgisinden okunur, boşsa
  /// e-posta bağlantısı gizlenir.
  final String? contactEmail;

  @override
  ConsumerState<TeamSection> createState() => _TeamSectionState();
}

class _TeamSectionState extends ConsumerState<TeamSection> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(
        () => ref.read(teamViewModelProvider.notifier).fetch(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(teamViewModelProvider);
    final clubInfo = ref.watch(clubInfoViewModelProvider).info;
    final email = widget.contactEmail ?? clubInfo?.contactEmail ?? '';

    return TfSectionFrame(
      tone: TfSectionTone.surface,
      number: LandingSectionId.team.number,
      eyebrow: l10n.teamEyebrow,
      title: l10n.teamTitle,
      backdrop: [TfDecor.teamDots.positioned(const TfDotPattern())],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMembersArea(state),
          SizedBox(height: context.isDesktop ? TfSpacing.s56 : TfSpacing.s40),
          JoinPanel(
            onJoin: widget.onJoin,
            email: email,
            isApplicationOpen: clubInfo?.isApplicationOpen,
          ),
        ],
      ),
    );
  }

  Widget _buildMembersArea(TeamState state) {
    final l10n = context.l10n;
    if (state.isError) {
      return TfErrorState(
        message: l10n.teamErrorMessage,
        onRetry: () =>
            unawaited(ref.read(teamViewModelProvider.notifier).fetch()),
      );
    }
    if (state.isFetching) {
      return const TfLoadingState();
    }
    if (state.members.isEmpty) {
      return TfEmptyState(title: l10n.teamEmptyTitle);
    }
    return _MemberGrid(members: state.members);
  }
}

/// Üye kartlarını CSS `flex-wrap` gibi dizer: satıra sığan kart sayısı kart
/// taban genişliğinden ([TfSizes.memberCardBasis]) hesaplanır, kartlar satırı
/// doldurmak için büyür ama [TfSizes.memberCardMaxWidth]'i aşmaz, satırlar
/// ortalanır ve bir satırdaki kartlar aynı yüksekliktedir. 1024 px'te beş
/// kart tek satıra sığar.
class _MemberGrid extends StatelessWidget {
  const _MemberGrid({required this.members});

  final List<MemberModel> members;

  static const double _gap = TfSpacing.s20;

  @override
  Widget build(BuildContext context) {
    final basis = context.isMobile
        ? TfSizes.memberCardBasisMobile
        : TfSizes.memberCardBasis;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final perRow = math.max(
          1,
          ((width + _gap) / (basis + _gap) + precisionErrorTolerance).floor(),
        );
        final rows = <List<MemberModel>>[
          for (var i = 0; i < members.length; i += perRow)
            members.sublist(i, math.min(i + perRow, members.length)),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) TfGap.h20,
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < rows[r].length; c++) ...[
                      if (c > 0) TfGap.w20,
                      SizedBox(
                        width: _cardWidth(width, rows[r].length),
                        child: MemberCard(member: rows[r][c]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static double _cardWidth(double width, int count) {
    final share = (width - _gap * (count - 1)) / count;
    return math.min(share, TfSizes.memberCardMaxWidth);
  }
}
