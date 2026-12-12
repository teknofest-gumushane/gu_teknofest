import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/features/landing/view/widget/social_account.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/mixin/external_link_mixin.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:material_ui/material_ui.dart';

/// Sosyal medya bölümü: kulübün Instagram, WhatsApp, YouTube, LinkedIn ve
/// NSosyal hesaplarına giden büyük kare ikon karoları.
///
/// Uzay görünümü (#123): deep tonlu bant, seyrek yıldızlar ve sağda dikeyde
/// ortalı iki yörünge halkası. Yıldızlar yalnız sakin göz kırpar (D-52;
/// halkalar durağan, bant ekrandan çıkınca ya da hareket azaltma açıkken
/// durur). Masaüstünde başlık solda, karolar sağdadır;
/// dar ekranda karolar başlığın altında beş sütunluk bir ızgaradadır.
///
/// [urls] verilmezse adresler `clubInfoViewModelProvider`'dan okunur. Adresi
/// boş ya da geçersiz olan hesaplar gizlenir; hiç geçerli adres yoksa bölüm
/// boş durum mesajıyla görünür kalır.
class SocialsSection extends ConsumerStatefulWidget {
  /// Sosyal medya bölümünü oluşturur.
  const SocialsSection({this.urls, this.onOpen, super.key});

  /// Hesap → adres. `null` ise kulüp bilgisinden (`ClubInfoModel`) okunur.
  final Map<SocialAccount, String>? urls;

  /// Test için; `null` ise [ExternalLinkMixin.openExternalLink] kullanılır.
  final Future<bool> Function(Uri uri)? onOpen;

  @override
  ConsumerState<SocialsSection> createState() => _SocialsSectionState();
}

class _SocialsSectionState extends ConsumerState<SocialsSection>
    with ExternalLinkMixin {
  @override
  void initState() {
    super.initState();
    _fetchIfNeeded();
  }

  @override
  void didUpdateWidget(SocialsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.urls != null && widget.urls == null) {
      _fetchIfNeeded();
    }
  }

  void _fetchIfNeeded() {
    if (widget.urls != null) return;
    unawaited(
      Future<void>.microtask(() async {
        if (!mounted) return;
        await ref.read(clubInfoViewModelProvider.notifier).fetch();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final body = _buildBody(context, l10n);
    // Karolar masaüstünde başlığın sağına çıkar; durum mesajları (hata,
    // yükleniyor, boş) her genişlikte başlığın altında tam genişliktedir.
    final beside = context.isDesktop && body is _SocialTiles;
    return TfSectionFrame(
      eyebrow: l10n.socialsEyebrow,
      title: l10n.socialsTitle,
      tone: TfSectionTone.deep,
      number: LandingSectionId.socials.number,
      pattern: TfSectionPattern.starsSparse,
      patternSeed: LandingSectionId.socials.index,
      // Koyu bantta yıldızlar yalnız sakin göz kırpar (D-52).
      motion: TfSpaceMotion.twinkle,
      trailing: beside ? body : null,
      trailingMaxWidth: _SocialTiles.maxRowWidth,
      backdrop: [
        TfDecor.socialsRingOuter.positioned(TfOrbitRings.ring()),
        TfDecor.socialsRingInner.positioned(
          TfOrbitRings.ring(dashed: true, tone: TfOrbitTone.faint),
        ),
      ],
      child: beside ? null : body,
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    final provided = widget.urls;
    if (provided != null) {
      return _buildLinks(
        context,
        l10n,
        (account) => provided[account],
      );
    }

    final clubState = ref.watch(clubInfoViewModelProvider);
    if (clubState.isError && clubState.info == null) {
      return TfErrorState(
        message: l10n.socialsErrorMessage,
        onBrand: true,
        onRetry: () =>
            unawaited(ref.read(clubInfoViewModelProvider.notifier).retry()),
      );
    }
    final info = clubState.info;
    if (info == null) {
      return const TfLoadingState(onBrand: true);
    }
    return _buildLinks(context, l10n, (account) => account.urlIn(info));
  }

  Widget _buildLinks(
    BuildContext context,
    AppLocalizations l10n,
    String? Function(SocialAccount account) resolveUrl,
  ) {
    final entries = <({SocialAccount account, Uri uri})>[];
    for (final account in SocialAccount.values) {
      final raw = resolveUrl(account) ?? '';
      final uri = ExternalLinks.web(raw);
      if (uri != null) {
        entries.add((account: account, uri: uri));
      }
    }

    if (entries.isEmpty) {
      return TfEmptyState(title: l10n.socialsEmptyTitle, onBrand: true);
    }
    return _SocialTiles(
      tiles: [
        for (final entry in entries)
          (
            icon: entry.account.icon,
            label: entry.account.label(l10n),
            onPressed: () => unawaited(_handlePressed(context, entry.uri)),
          ),
      ],
    );
  }

  Future<void> _handlePressed(BuildContext context, Uri uri) async {
    final opener = widget.onOpen ?? openExternalLink;
    final opened = await opener(uri);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(context.l10n.linkOpenFailed)));
  }
}

/// Sosyal medya karoları: beş sütunluk ızgara gibi dizilir. Karo kenarı
/// satırın beş karoya bölünmesiyle bulunur ([TfSizes.tapTarget] –
/// [TfSizes.socialTile]); bazı hesaplar gizlense de karo boyu değişmez.
class _SocialTiles extends StatelessWidget {
  const _SocialTiles({required this.tiles});

  /// Izgaradaki sütun sayısı (hesap sayısı).
  static const int columns = 5;

  /// Masaüstünde karo satırının en geniş hâli.
  static const double maxRowWidth =
      TfSizes.socialTile * columns + TfSpacing.s16 * (columns - 1);

  final List<({TfIconData icon, String label, VoidCallback onPressed})> tiles;

  @override
  Widget build(BuildContext context) {
    final gap = context.isMobile ? TfSpacing.s10 : TfSpacing.s16;
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - gap * (columns - 1);
        final side = (available / columns).clamp(
          TfSizes.tapTarget,
          TfSizes.socialTile,
        );
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles)
              TfIconButton(
                icon: tile.icon,
                label: tile.label,
                tile: true,
                tileSize: side,
                onPressed: tile.onPressed,
              ),
          ],
        );
      },
    );
  }
}
