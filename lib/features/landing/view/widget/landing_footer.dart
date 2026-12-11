import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/core/constants/app_constants.dart';
import 'package:gu_teknofest/core/di/app_clock_provider.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/mixin/external_link_mixin.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:gu_teknofest/product/widget/tf_max_width_box.dart';

/// Genel sayfanın alt bilgisi: kimlik, iletişim, görseller ve alt satır
/// (bilgilendirme notu ve telif).
///
/// İçeriği boş olan alanlar ve bütün alanları boş olan bloklar çizilmez.
class LandingFooter extends ConsumerWidget {
  /// Alt bilgiyi oluşturur. İsteğe bağlı alanlar testler için dışarıdan
  /// verilebilir; varsayılanlar ARB, kulüp bilgisi ve [AppAssets]'ten okunur.
  const LandingFooter({
    this.year,
    this.address,
    this.note,
    this.contactEmail,
    this.universityLogo = AppAssets.universityLogo,
    this.campusImage = AppAssets.campusImage,
    super.key,
  });

  /// Telif satırındaki yıl; verilmezse uygulama saatine göre Türkiye'de
  /// içinde bulunulan yıl ([currentYearProvider], D-34).
  final int? year;

  /// Adres satırı; `null` ise `l10n.footerAddress` kullanılır.
  final String? address;

  /// Bilgilendirme notu; `null` ise `l10n.footerNote` kullanılır.
  final String? note;

  /// İletişim e-posta adresi; `null` ise kulüp bilgisinden okunur.
  final String? contactEmail;

  /// Üniversite logosunun varlık yolu; `null` ise gösterilmez.
  final String? universityLogo;

  /// Kampüs görselinin varlık yolu; `null` ise gösterilmez.
  final String? campusImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    final resolvedAddress = (address ?? l10n.footerAddress).trim();
    final resolvedNote = (note ?? l10n.footerNote).trim();
    final rawEmail =
        contactEmail ??
        ref.watch(clubInfoViewModelProvider).info?.contactEmail ??
        '';
    final trimmedEmail = rawEmail.trim();
    final mailUri = ExternalLinks.mail(trimmedEmail);
    final uniLogo = _nonEmptyOrNull(universityLogo);
    final campusImg = _nonEmptyOrNull(campusImage);

    final hasContact = resolvedAddress.isNotEmpty || mailUri != null;
    final hasMedia = uniLogo != null || campusImg != null;
    final hasExtra = hasContact || hasMedia || resolvedNote.isNotEmpty;

    final blocks = <Widget>[
      const _FooterIdentity(),
      if (hasContact)
        _FooterContact(
          address: resolvedAddress,
          email: trimmedEmail,
          mailUri: mailUri,
        ),
      if (hasMedia)
        _FooterMedia(universityLogo: uniLogo, campusImage: campusImg),
    ];

    return ColoredBox(
      color: colors.brandPurple,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: TfSpacing.s48),
        child: TfMaxWidthBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (context.isDesktop && blocks.length > 1)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < blocks.length; i++) ...[
                      if (i > 0) TfGap.w24,
                      Expanded(child: blocks[i]),
                    ],
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < blocks.length; i++) ...[
                      if (i > 0) TfGap.h24,
                      blocks[i],
                    ],
                  ],
                ),
              if (hasExtra) ...[
                TfGap.h24,
                ColoredBox(
                  color: colors.glassBorder,
                  child: const SizedBox(
                    height: TfSizes.borderThin,
                    width: double.infinity,
                  ),
                ),
                TfGap.h16,
              ] else
                TfGap.h16,
              if (resolvedNote.isNotEmpty) ...[
                Text(
                  resolvedNote,
                  style: tf.text.bodySmall.copyWith(color: colors.onBrandMuted),
                ),
                TfGap.h8,
              ],
              Text(
                l10n.footerCopyright(
                  '${year ?? ref.watch(currentYearProvider)}',
                ),
                style: tf.text.bodySmall.copyWith(color: colors.onBrandMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _nonEmptyOrNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}

class _FooterIdentity extends StatelessWidget {
  const _FooterIdentity();

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        const TfLogo(
          size: TfSizes.headerLogoLarge,
          decorative: true,
          plate: true,
        ),
        TfGap.w12,
        Flexible(
          child: Text(
            '${l10n.brandUniversity} ${l10n.brandName}',
            style: tf.text.title.copyWith(color: colors.onBrand),
          ),
        ),
      ],
    );
  }
}

class _FooterContact extends StatelessWidget {
  const _FooterContact({
    required this.address,
    required this.email,
    required this.mailUri,
  });

  final String address;
  final String email;
  final Uri? mailUri;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final uri = mailUri;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (address.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: TfSpacing.s2),
                child: TfIcon(
                  TfIcons.location,
                  size: TfSizes.iconSm,
                  color: colors.onBrand,
                ),
              ),
              TfGap.w8,
              Expanded(
                child: Text(
                  address,
                  style: tf.text.bodySmall.copyWith(color: colors.onBrand),
                ),
              ),
            ],
          ),
        if (address.isNotEmpty && uri != null) TfGap.h8,
        if (uri != null)
          TfExternalLink(
            label: email,
            uri: uri,
            icon: TfIcons.email,
            onBrand: true,
          ),
      ],
    );
  }
}

class _FooterMedia extends StatelessWidget {
  const _FooterMedia({
    required this.universityLogo,
    required this.campusImage,
  });

  final String? universityLogo;
  final String? campusImage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uniLogo = universityLogo;
    final campusImg = campusImage;
    return Wrap(
      spacing: TfSpacing.s16,
      runSpacing: TfSpacing.s16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (uniLogo != null)
          Semantics(
            image: true,
            label: l10n.footerUniversityLogoSemantics,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: TfSizes.footerLogo),
              child: Image.asset(
                uniLogo,
                height: TfSizes.footerLogo,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
        if (campusImg != null)
          Semantics(
            image: true,
            label: l10n.footerCampusImageSemantics,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: TfSizes.footerImageWidth,
                maxHeight: TfSizes.footerLogo,
              ),
              child: ClipRRect(
                borderRadius: TfRadius.mdAll,
                child: Image.asset(
                  campusImg,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
