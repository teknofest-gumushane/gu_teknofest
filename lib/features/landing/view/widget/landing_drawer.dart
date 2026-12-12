import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Dar ekranlardaki (1024 px altı) koyu çekmece menü: numaralı bölüm
/// linkleri ve "Takıma Katıl" butonu.
class LandingDrawer extends StatelessWidget {
  /// Çekmeceyi oluşturur.
  const LandingDrawer({
    required this.onSectionSelected,
    required this.onJoin,
    super.key,
  });

  /// Bir bölüm seçildi.
  final ValueChanged<LandingSectionId> onSectionSelected;

  /// "Takıma Katıl" basıldı.
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final closeLabel = l10n.navCloseMenu;
    return Drawer(
      width: TfSizes.drawerWidth,
      backgroundColor: colors.brandDark,
      surfaceTintColor: Colors.transparent,
      shape: Border(left: BorderSide(color: colors.bandLine)),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: TfSpacing.s24,
                end: TfSpacing.s16,
                top: TfSpacing.s16,
                bottom: TfSpacing.s16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.navMenuTitle,
                        style: tf.text.title.copyWith(color: colors.onBrand),
                      ),
                    ),
                  ),
                  TfIconButton(
                    icon: TfIcons.close,
                    label: closeLabel,
                    onBrand: true,
                    variant: TfIconButtonVariant.outlined,
                    onPressed: () => Scaffold.of(context).closeEndDrawer(),
                  ),
                ],
              ),
            ),
            Divider(height: TfSizes.borderThin, color: colors.bandLine),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: TfSpacing.s8),
                children: [
                  for (final id in LandingSectionId.menu)
                    _DrawerLink(
                      number: TfSectionFrame.formatNumber(id.number),
                      label: id.label(l10n),
                      onTap: () => onSectionSelected(id),
                    ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.bandLine)),
              ),
              child: Padding(
                padding: TfInsets.all24,
                child: TfButton(
                  label: l10n.navJoin,
                  onPressed: onJoin,
                  onBrand: true,
                  size: TfButtonSize.large,
                  glow: true,
                  expand: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Çekmecedeki bölüm linki: soluk sıra numarası + bölüm adı. Üzerine gelince
/// hafif beyaz zemin, odakta içeriden beyaz çerçeve.
class _DrawerLink extends StatelessWidget {
  const _DrawerLink({
    required this.number,
    required this.label,
    required this.onTap,
  });

  final String number;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        animationDuration: tf.duration(TfMotion.fast),
        padding: const WidgetStatePropertyAll(TfInsets.drawerItem),
        minimumSize: const WidgetStatePropertyAll(Size(0, TfSizes.tapTarget)),
        alignment: AlignmentDirectional.centerStart,
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStatePropertyAll(colors.onBrand),
        textStyle: WidgetStatePropertyAll(tf.text.titleSmall),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.pressed)
              ? colors.bandFill
              : Colors.transparent,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: colors.onBrand, width: TfSizes.focusRing)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Text(
              number,
              style: tf.text.overline.copyWith(color: colors.onBrandSubtle),
            ),
          ),
          TfGap.w16,
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
