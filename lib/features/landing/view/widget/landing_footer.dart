import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/core/constants/app_constants.dart';
import 'package:gu_teknofest/core/di/app_clock_provider.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_view_model.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/mixin/external_link_mixin.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:gu_teknofest/product/widget/tf_max_width_box.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';
import 'package:material_ui/material_ui.dart';

/// Genel sayfanın alt bilgisi (uzay görünümü, #123): `brandDark` zemin,
/// üstte mavi → kırmızı → mavi ince ışık çizgisi; kimlik ve bilgilendirme
/// notu, menü linkleri, iletişim, üniversite logosu ve kampüs görseli
/// masaüstünde dört, tablette iki, telefonda tek sütunda; altta telif ve
/// "Sayfanın başına git".
///
/// Arkada seyrek yıldızlar vardır ve yalnız sakin göz kırpar (D-52,
/// [TfSpaceMotion.twinkle]); alt bilgi ekranda değilken durur. Hareket
/// azaltma açıkken yıldızlar çizilmez (önceki görüntü korunur).
///
/// İçeriği boş olan alanlar ve bütün alanları boş olan bloklar çizilmez.
/// Menü sütunu yalnız [onSectionSelected] verilince çizilir.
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
    this.onSectionSelected,
    this.onBackToTop,
    super.key,
  });

  /// Sütunların esneklik oranları (önizleme: 1.4fr .7fr 1.1fr 1fr).
  static const int _identityFlex = 14;
  static const int _menuFlex = 7;
  static const int _contactFlex = 11;
  static const int _mediaFlex = 10;

  /// Yıldız deseninin tohumu: bölümlerin tohumlarından (bölüm sırası)
  /// farklı, son bölümden sonraki sıra.
  static final int starSeed = LandingSectionId.values.length;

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

  /// Menü linkine basıldı (üst bardaki gibi ilgili bölüme kaydırır);
  /// `null` ise menü sütunu çizilmez.
  final ValueChanged<LandingSectionId>? onSectionSelected;

  /// "Sayfanın başına git" basıldı; `null` ise içinde bulunulan kaydırma
  /// alanı en başa kaydırılır.
  final VoidCallback? onBackToTop;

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
    final onSection = onSectionSelected;

    final hasContact = resolvedAddress.isNotEmpty || mailUri != null;
    final hasMedia = uniLogo != null || campusImg != null;

    final blocks = <({int flex, Widget child})>[
      (flex: _identityFlex, child: _FooterIdentity(note: resolvedNote)),
      if (onSection != null)
        (flex: _menuFlex, child: _FooterMenu(onSelected: onSection)),
      if (hasContact)
        (
          flex: _contactFlex,
          child: _FooterContact(
            address: resolvedAddress,
            email: trimmedEmail,
            mailUri: mailUri,
          ),
        ),
      if (hasMedia)
        (
          flex: _mediaFlex,
          child: _FooterMedia(universityLogo: uniLogo, campusImage: campusImg),
        ),
    ];

    return TfSpaceBackdrop(
      motion: TfSpaceMotion.twinkle,
      child: DecoratedBox(
        decoration: BoxDecoration(color: colors.brandDark),
        child: Stack(
          children: [
            Positioned.fill(
              child: TfStarField(
                density: TfStarDensity.sparse,
                seed: starSeed,
                animated: true,
                // Alt bilgide önceden yıldız yoktu: hareket azaltma açıkken
                // çizilmez, görüntü bugünküyle aynı kalır.
                motionOnly: true,
              ),
            ),
            TfMaxWidthBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      top: TfSpacing.s64,
                      bottom: TfSpacing.s40,
                    ),
                    child: _buildGrid(context, blocks),
                  ),
                  _FooterBottomBar(
                    copyright: l10n.footerCopyright(
                      '${year ?? ref.watch(currentYearProvider)}',
                    ),
                    onBackToTop: onBackToTop ?? () => _scrollToTop(context),
                  ),
                ],
              ),
            ),
            Positioned(
              key: const ValueKey('landing-footer-light-line'),
              left: 0,
              right: 0,
              top: 0,
              height: TfSizes.accentBarThickness,
              child: ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: TfGradients.footerLine),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Masaüstünde tek satır, tablette ikişerli satırlar, telefonda tek sütun.
  Widget _buildGrid(
    BuildContext context,
    List<({int flex, Widget child})> blocks,
  ) {
    if (context.isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < blocks.length; i++) ...[
            if (i > 0) TfGap.w40,
            Expanded(flex: blocks[i].flex, child: blocks[i].child),
          ],
        ],
      );
    }
    if (context.isTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < blocks.length; i += 2) ...[
            if (i > 0) TfGap.h40,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: blocks[i].child),
                TfGap.w40,
                Expanded(
                  child: i + 1 < blocks.length
                      ? blocks[i + 1].child
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) TfGap.h40,
          blocks[i].child,
        ],
      ],
    );
  }

  static void _scrollToTop(BuildContext context) {
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null) return;
    unawaited(
      position.animateTo(
        position.minScrollExtent,
        duration: context.tf.duration(TfMotion.scroll),
        curve: TfMotion.emphasized,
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
  const _FooterIdentity({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: TfShadows.halo(colors.bandHover),
              ),
              child: const TfLogo(
                size: TfSizes.footerPlate,
                decorative: true,
                plate: true,
              ),
            ),
            const SizedBox(width: TfSpacing.s14),
            Flexible(
              child: Text(
                l10n.footerBrandFull,
                style: tf.text.titleSmall.copyWith(color: colors.onBrand),
              ),
            ),
          ],
        ),
        if (note.isNotEmpty) ...[
          TfGap.h16,
          Text(
            note,
            style: tf.text.bodySmall.copyWith(color: colors.onBrandMuted),
          ),
        ],
      ],
    );
  }
}

/// Sütun başlığı: kısa kırmızı çizgi ve büyük harfli küçük etiket.
class _FooterHeading extends StatelessWidget {
  const _FooterHeading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            key: const ValueKey('landing-footer-heading-bar'),
            width: TfSizes.eyebrowBarShort,
            height: TfSizes.accentBarThickness,
            decoration: BoxDecoration(
              color: colors.accent,
              borderRadius: TfRadius.smAll,
            ),
          ),
        ),
        const SizedBox(width: TfSpacing.s10),
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              label.trUpper(),
              style: tf.text.overline.copyWith(color: colors.onBrandSubtle),
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterMenu extends StatelessWidget {
  const _FooterMenu({required this.onSelected});

  final ValueChanged<LandingSectionId> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _FooterHeading(label: l10n.navMenuTitle),
        const SizedBox(height: TfSpacing.s14),
        for (final id in LandingSectionId.menu)
          _FooterLink(
            key: ValueKey('landing-footer-link-${id.name}'),
            label: id.label(l10n),
            onTap: () => onSelected(id),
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
                  style: tf.text.bodySmall.copyWith(
                    color: colors.onBrandMuted,
                  ),
                ),
              ),
            ],
          ),
        if (uri != null)
          // Bağlantının iç boşluğu sola taşırılır: e-posta ikonu adres
          // ikonuyla aynı hizada durur, odak çerçevesi dışarıda kalır.
          Transform.translate(
            offset: Offset(-TfInsets.navLink.left, 0),
            child: TfExternalLink(
              label: email,
              uri: uri,
              icon: TfIcons.email,
              onBrand: true,
            ),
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
    final colors = context.tf.colors;
    final l10n = context.l10n;
    final uniLogo = universityLogo;
    final campusImg = campusImage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (uniLogo != null)
          Semantics(
            image: true,
            label: l10n.footerUniversityLogoSemantics,
            child: Container(
              width: TfSizes.footerPlate,
              height: TfSizes.footerPlate,
              padding: const EdgeInsets.all(TfSpacing.s4),
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                uniLogo,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
        if (uniLogo != null && campusImg != null) TfGap.h16,
        if (campusImg != null)
          Semantics(
            image: true,
            label: l10n.footerCampusImageSemantics,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: TfSizes.footerImageWidth,
              ),
              child: AspectRatio(
                aspectRatio: TfSizes.campusImageAspectRatio,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: TfRadius.mdAll,
                    border: Border.all(color: colors.bandLine),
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
            ),
          ),
      ],
    );
  }
}

/// Alt satır: ince ayraç, telif ve "Sayfanın başına git".
class _FooterBottomBar extends StatelessWidget {
  const _FooterBottomBar({required this.copyright, required this.onBackToTop});

  final String copyright;
  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.bandLine)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          top: TfSpacing.s20,
          bottom: TfSpacing.s28,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: TfSpacing.s24,
          runSpacing: TfSpacing.s12,
          children: [
            Text(
              copyright,
              style: tf.text.bodySmall.copyWith(color: colors.onBrandMuted),
            ),
            _FooterLink(
              key: const ValueKey('landing-footer-back-to-top'),
              label: context.l10n.navHome,
              onTap: onBackToTop,
              strong: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Alt bilgi içi link (sayfa içinde kaydırır).
///
/// Menü linki ([strong] `false`): soluk beyaz, üzerine gelince ya da odakta
/// beyaz. "Başa dön" ([strong] `true`): beyaz, kalın, yukarı ok; üzerine
/// gelince kırmızı alt çizgi; dokunma hedefi en az [TfSizes.tapTarget].
/// Odakta metnin dışında beyaz çerçeve; Enter ve Space ile çalışır.
class _FooterLink extends ConsumerStatefulWidget {
  const _FooterLink({
    required this.label,
    required this.onTap,
    this.strong = false,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool strong;

  @override
  ConsumerState<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends ConsumerState<_FooterLink> {
  bool _hovered = false;
  bool _focused = false;

  void _activate() => widget.onTap();

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final active = _hovered || _focused;
    final strong = widget.strong;
    final color = strong || active ? colors.onBrand : colors.onBrandMuted;
    final style = (strong ? tf.text.label : tf.text.bodySmall).copyWith(
      color: color,
      decoration: strong && active
          ? TextDecoration.underline
          : TextDecoration.none,
      decorationColor: colors.accent,
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: AnimatedDefaultTextStyle(
            duration: tf.duration(TfMotion.fast),
            curve: TfMotion.standard,
            style: style,
            child: Text(widget.label),
          ),
        ),
        if (strong) ...[
          const SizedBox(width: TfSpacing.s6),
          RotatedBox(
            quarterTurns: 3,
            child: TfIcon(
              TfIcons.arrowForward,
              size: TfSizes.iconSm,
              color: colors.onBrand,
            ),
          ),
        ],
      ],
    );

    return Semantics(
      container: true,
      button: true,
      label: widget.label,
      onTap: _activate,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _activate,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: strong ? TfSizes.tapTarget : 0,
                ),
                child: Padding(
                  padding: strong
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(vertical: TfSpacing.s6),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      content,
                      if (_focused)
                        Positioned(
                          key: const ValueKey('landing-footer-link-focus'),
                          left: -TfSpacing.s4,
                          right: -TfSpacing.s4,
                          top: -TfSpacing.s2,
                          bottom: -TfSpacing.s2,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: TfRadius.smAll,
                                border: Border.all(
                                  color: colors.onBrand,
                                  width: TfSizes.focusRing,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
