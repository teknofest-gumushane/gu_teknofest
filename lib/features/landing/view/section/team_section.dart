import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/provider/team_state.dart';
import 'package:gu_teknofest/features/landing/provider/team_view_model.dart';
import 'package:gu_teknofest/features/landing/view/widget/member_card.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/mixin/external_link_mixin.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_responsive_grid.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';

/// Ekibimiz bölümü: aktif üye kartları, "Ekibe Katıl" butonu ve iletişim
/// e-posta bağlantısı.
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
    final rawEmail =
        widget.contactEmail ??
        ref.watch(clubInfoViewModelProvider).info?.contactEmail ??
        '';
    final trimmedEmail = rawEmail.trim();
    final mailUri = ExternalLinks.mail(trimmedEmail);

    return TfSectionFrame(
      eyebrow: l10n.teamEyebrow,
      title: l10n.teamTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMembersArea(state),
          TfGap.h32,
          Wrap(
            spacing: TfSpacing.s24,
            runSpacing: TfSpacing.s12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TfButton(label: l10n.teamJoin, onPressed: widget.onJoin),
              if (mailUri != null)
                TfExternalLink(
                  label: trimmedEmail,
                  uri: mailUri,
                  icon: TfIcons.email,
                ),
            ],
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
    return TfResponsiveGrid(
      children: [
        for (final member in state.members) MemberCard(member: member),
      ],
    );
  }
}
