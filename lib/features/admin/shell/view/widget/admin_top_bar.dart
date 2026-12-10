import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:material_ui/material_ui.dart';

/// Dar ekran (< 1024 px) admin üst barı: logo, başlık ve çekmece düğmesi.
class AdminTopBar extends StatelessWidget {
  /// Üst barı oluşturur.
  const AdminTopBar({required this.onOpenMenu, super.key});

  /// Hamburger düğmesine basıldı.
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    return Material(
      color: colors.headerBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.pageGutter,
            vertical: TfSpacing.s12,
          ),
          child: Row(
            children: [
              const TfLogo(
                size: TfSizes.headerLogoSmall,
                plate: true,
                decorative: true,
              ),
              TfGap.w12,
              Expanded(
                child: Text(
                  l10n.adminPanelTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tf.text.title.copyWith(color: colors.onBrand),
                ),
              ),
              TfGap.w12,
              TfIconButton(
                icon: TfIcons.menu,
                label: l10n.navOpenMenu,
                onBrand: true,
                onPressed: onOpenMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
