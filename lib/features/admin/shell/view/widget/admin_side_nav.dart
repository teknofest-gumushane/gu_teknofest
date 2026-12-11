import 'package:gu_teknofest/features/admin/shell/admin_destination.dart';
import 'package:gu_teknofest/features/admin/shell/view/widget/admin_nav_list.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_logo.dart';
import 'package:material_ui/material_ui.dart';

/// Masaüstü (≥ 1024 px) sabit yan menüsü.
class AdminSideNav extends StatelessWidget {
  /// Yan menüyü oluşturur.
  const AdminSideNav({
    required this.selected,
    required this.onSelected,
    required this.onViewSite,
    required this.onSignOut,
    this.email,
    super.key,
  });

  /// Seçili hedef.
  final AdminDestination? selected;

  /// Oturumdaki yöneticinin e-posta adresi.
  final String? email;

  /// Menü öğesi seçildi.
  final ValueChanged<AdminDestination> onSelected;

  /// "Siteyi görüntüle" basıldı.
  final VoidCallback onViewSite;

  /// "Çıkış yap" basıldı.
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;

    return Semantics(
      container: true,
      label: l10n.adminPanelTitle,
      child: Material(
        color: colors.brandPurple,
        child: SizedBox(
          width: TfSizes.adminSideNavWidth,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: TfInsets.all16,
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tf.text.title.copyWith(color: colors.onBrand),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: TfSizes.borderThin, color: colors.glassBorder),
                Expanded(
                  child: AdminNavList(
                    selected: selected,
                    email: email,
                    onSelected: onSelected,
                    onViewSite: onViewSite,
                    onSignOut: onSignOut,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
