import 'package:gu_teknofest/features/admin/shell/admin_destination.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Yan menü ve çekmece içinde paylaşılan admin gezinme listesi.
///
/// Üstte bölüm öğeleri, altta "Siteyi görüntüle", oturum e-postası ve "Çıkış
/// yap" düğmeleri yer alır.
class AdminNavList extends StatelessWidget {
  /// Gezinme listesini oluşturur.
  const AdminNavList({
    required this.selected,
    required this.onSelected,
    required this.onViewSite,
    required this.onSignOut,
    this.email,
    super.key,
  });

  /// Seçili hedef; bilinmiyorsa `null`.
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
    final currentEmail = email;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: TfInsets.all12,
            children: [
              for (final destination in AdminDestination.values) ...[
                _AdminNavTile(
                  icon: destination.icon,
                  label: destination.label(l10n),
                  isSelected: destination == selected,
                  onPressed: () => onSelected(destination),
                ),
                TfGap.h4,
              ],
            ],
          ),
        ),
        Divider(height: TfSizes.borderThin, color: colors.glassBorder),
        Padding(
          padding: TfInsets.all12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _AdminNavTile(
                icon: TfIcons.public,
                label: l10n.adminNavViewSite,
                isSelected: false,
                onPressed: onViewSite,
              ),
              if (currentEmail != null && currentEmail.isNotEmpty) ...[
                TfGap.h8,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TfSpacing.s12,
                  ),
                  child: Text(
                    currentEmail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tf.text.caption.copyWith(color: colors.onBrandMuted),
                  ),
                ),
              ],
              TfGap.h4,
              _AdminNavTile(
                icon: TfIcons.logout,
                label: l10n.adminSignOut,
                isSelected: false,
                onPressed: onSignOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminNavTile extends StatelessWidget {
  const _AdminNavTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final TfIconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;

    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        animationDuration: tf.duration(TfMotion.fast),
        alignment: Alignment.centerLeft,
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: TfSpacing.s12,
            vertical: TfSpacing.s8,
          ),
        ),
        minimumSize: const WidgetStatePropertyAll(
          Size.fromHeight(TfSizes.tapTarget),
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: TfRadius.mdAll),
        ),
        textStyle: WidgetStatePropertyAll(tf.text.label),
        backgroundColor: WidgetStatePropertyAll(
          isSelected ? colors.glass : null,
        ),
        overlayColor: WidgetStatePropertyAll(colors.glass),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              isSelected ||
                  states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? colors.onBrand
              : colors.onBrandMuted,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: colors.onBrand, width: TfSizes.focusRing)
              : BorderSide.none,
        ),
      ),
      child: Semantics(
        selected: isSelected,
        child: Row(
          children: [
            TfIcon(
              icon,
              color: isSelected ? colors.onBrand : colors.onBrandMuted,
            ),
            TfGap.w12,
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
