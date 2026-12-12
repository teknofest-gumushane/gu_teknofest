import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:gu_teknofest/product/widget/tf_max_width_box.dart';
import 'package:material_ui/material_ui.dart';

/// Genel sayfanın yapışkan üst barı: beyaz dairede logo ve marka adı,
/// masaüstünde (1024 px ve üstü) altı çizgili bölüm linkleri ve "Takıma
/// Katıl" butonu, dar ekranda menü butonu. Sayfa kaydırılınca küçülür, alt
/// çizgi ve gölge alır.
class LandingHeader extends StatelessWidget {
  /// Üst barı oluşturur.
  const LandingHeader({
    required this.isScrolled,
    required this.onLogoTap,
    required this.onSectionSelected,
    required this.onJoin,
    required this.onOpenMenu,
    super.key,
  });

  /// Sayfa kaydırıldı mı.
  final bool isScrolled;

  /// Logoya basıldı (sayfanın başına döner).
  final VoidCallback onLogoTap;

  /// Bir bölüm linkine basıldı.
  final ValueChanged<LandingSectionId> onSectionSelected;

  /// "Takıma Katıl" basıldı.
  final VoidCallback onJoin;

  /// Menü butonuna basıldı (dar ekran).
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    return AnimatedContainer(
      key: const ValueKey('landing-header-bar'),
      duration: tf.duration(TfMotion.base),
      curve: TfMotion.standard,
      decoration: BoxDecoration(
        color: colors.headerBackground,
        border: Border(
          bottom: BorderSide(
            color: isScrolled ? colors.bandLine : Colors.transparent,
          ),
        ),
        boxShadow: isScrolled ? TfShadows.header : const [],
      ),
      padding: EdgeInsets.symmetric(
        vertical: isScrolled ? TfSpacing.s8 : TfSpacing.s14,
      ),
      child: SafeArea(
        bottom: false,
        child: TfMaxWidthBox(
          child: Row(
            children: context.isDesktop
                ? [
                    _Brand(isScrolled: isScrolled, onTap: onLogoTap),
                    TfGap.w16,
                    // Linkler kalan genişliğe sığmazsa taşmak yerine birlikte
                    // küçülür (dar masaüstü, büyütülmüş yazı).
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final id in LandingSectionId.menu)
                                _NavLink(
                                  label: id.label(l10n),
                                  onTap: () => onSectionSelected(id),
                                ),
                              TfGap.w12,
                              TfButton(
                                label: l10n.navJoin,
                                onPressed: onJoin,
                                onBrand: true,
                                size: TfButtonSize.large,
                                glow: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ]
                : [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _Brand(isScrolled: isScrolled, onTap: onLogoTap),
                      ),
                    ),
                    TfGap.w16,
                    _MenuButton(onTap: onOpenMenu),
                  ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.isScrolled, required this.onTap});

  final bool isScrolled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final isMobile = context.isMobile;
    final plateSize = isScrolled
        ? TfSizes.headerPlateSmall
        : isMobile
        ? TfSizes.headerPlateMobile
        : TfSizes.headerPlate;
    return Semantics(
      button: true,
      label: l10n.navHome,
      child: InkWell(
        onTap: onTap,
        borderRadius: TfRadius.pillAll,
        hoverColor: colors.bandFill,
        focusColor: colors.bandHover,
        highlightColor: colors.bandFill,
        splashColor: Colors.transparent,
        child: Padding(
          // Sol boşluk yok: logo, alttaki bölümlerin içerik hizasından başlar.
          padding: EdgeInsetsDirectional.only(
            end: isMobile ? TfSpacing.s4 : TfSpacing.s10,
            top: TfSpacing.s2,
            bottom: TfSpacing.s2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                key: const ValueKey('landing-header-plate'),
                duration: tf.duration(TfMotion.base),
                curve: TfMotion.standard,
                width: plateSize,
                height: plateSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.card,
                  boxShadow: TfShadows.halo(colors.bandHover),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => TfLogo(
                    size: constraints.maxWidth,
                    decorative: true,
                    plate: true,
                  ),
                ),
              ),
              TfGap.w12,
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isMobile)
                      Text(
                        l10n.brandUniversity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tf.text.caption.copyWith(
                          color: colors.onBrandMuted,
                        ),
                      ),
                    Text(
                      l10n.brandName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (isMobile ? tf.text.labelLarge : tf.text.titleSmall)
                              .copyWith(color: colors.onBrand),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Üst bar bölüm linki: üzerine gelince ya da odakta yazı beyazlaşır ve
/// altında soldan sağa kırmızı bir çizgi açılır.
class _NavLink extends ConsumerStatefulWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  ConsumerState<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends ConsumerState<_NavLink> {
  final WidgetStatesController _states = WidgetStatesController();
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(_onStatesChanged);
  }

  @override
  void dispose() {
    _states
      ..removeListener(_onStatesChanged)
      ..dispose();
    super.dispose();
  }

  void _onStatesChanged() {
    final active = _isActive(_states.value);
    if (active == _active || !mounted) return;
    setState(() => _active = active);
  }

  static bool _isActive(Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused) ||
      states.contains(WidgetState.pressed);

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return TextButton(
      onPressed: widget.onTap,
      statesController: _states,
      style: ButtonStyle(
        animationDuration: tf.duration(TfMotion.fast),
        padding: const WidgetStatePropertyAll(TfInsets.navLink),
        minimumSize: const WidgetStatePropertyAll(Size(0, TfSizes.tapTarget)),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        textStyle: WidgetStatePropertyAll(tf.text.label),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => _isActive(states) ? colors.onBrand : colors.onBrandMuted,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: colors.onBrand, width: TfSizes.focusRing)
              : BorderSide.none,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Text(widget.label),
          Positioned(
            left: 0,
            right: 0,
            bottom: -TfSpacing.s6,
            height: TfSizes.accentBarThickness,
            // Ölçeği sıfırken isabet testine girmez (tekil dönüşüm matrisi).
            child: IgnorePointer(
              child: AnimatedContainer(
                key: const ValueKey('landing-nav-underline'),
                duration: tf.duration(TfMotion.fast),
                curve: TfMotion.standard,
                transformAlignment: AlignmentDirectional.centerStart,
                transform: Matrix4.diagonal3Values(_active ? 1 : 0, 1, 1),
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: TfRadius.pillAll,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TfIconButton(
    icon: TfIcons.menu,
    label: context.l10n.navOpenMenu,
    onBrand: true,
    variant: TfIconButtonVariant.tinted,
    onPressed: onTap,
  );
}
