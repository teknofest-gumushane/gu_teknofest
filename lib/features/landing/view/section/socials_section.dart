import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/view/widget/social_account.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/mixin/external_link_mixin.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_empty_state.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Sosyal medya bölümü: kulübün Instagram, WhatsApp, YouTube ve LinkedIn
/// hesaplarına giden yuvarlak ikon butonları.
///
/// Adresi boş ya da geçersiz olan hesaplar gizlenir; hiç geçerli adres yoksa
/// bölüm boş durum mesajıyla görünür kalır.
class SocialsSection extends ConsumerWidget with ExternalLinkMixin {
  /// Sosyal medya bölümünü oluşturur.
  const SocialsSection({this.urls, this.onOpen, super.key});

  /// Hesap → adres. `null` ise her hesabın [SocialAccount.defaultUrl] değeri
  /// kullanılır.
  final Map<SocialAccount, String>? urls;

  /// Test için; `null` ise [openExternalLink] kullanılır.
  final Future<bool> Function(Uri uri)? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provided = urls;
    final entries = <({SocialAccount account, Uri uri})>[];

    for (final account in SocialAccount.values) {
      final raw = provided == null
          ? account.defaultUrl
          : (provided[account] ?? '');
      final uri = ExternalLinks.web(raw);
      if (uri != null) {
        entries.add((account: account, uri: uri));
      }
    }

    return TfSectionFrame(
      eyebrow: l10n.socialsEyebrow,
      title: l10n.socialsTitle,
      alternate: true,
      child: entries.isEmpty
          ? TfEmptyState(title: l10n.socialsEmptyTitle)
          : Wrap(
              spacing: TfSpacing.s16,
              runSpacing: TfSpacing.s16,
              children: [
                for (final entry in entries)
                  TfIconButton(
                    icon: entry.account.icon,
                    label: entry.account.label(l10n),
                    filled: true,
                    onPressed: () =>
                        unawaited(_handlePressed(context, entry.uri)),
                  ),
              ],
            ),
    );
  }

  Future<void> _handlePressed(BuildContext context, Uri uri) async {
    final opener = onOpen ?? openExternalLink;
    final opened = await opener(uri);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(context.l10n.linkOpenFailed)));
  }
}
