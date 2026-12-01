import 'dart:async';

import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/mixin/external_link_mixin.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Metin biçimli dış bağlantı: isteğe bağlı öndeki ikon ve etiket.
///
/// Açık zeminde `colors.primary`, [onBrand] `true` iken `colors.onBrand`
/// rengindedir. Üzerine gelince altı çizilir; klavye (Tab, Enter, Space) ve
/// ekran okuyucu (`Semantics(link: true)`) destekler. Bağlantı açılamazsa
/// `l10n.linkOpenFailed` bildirimi gösterir.
class TfExternalLink extends StatelessWidget with ExternalLinkMixin {
  /// Dış bağlantı widget'ını oluşturur.
  const TfExternalLink({
    required this.label,
    required this.uri,
    this.icon,
    this.onBrand = false,
    this.onOpen,
    super.key,
  });

  /// Görünen bağlantı metni ve ekran okuyucu etiketi.
  final String label;

  /// Açılacak hedef adres.
  final Uri uri;

  /// İsteğe bağlı öndeki ikon.
  final TfIconData? icon;

  /// Koyu / mor zemin üstünde mi.
  final bool onBrand;

  /// Test için açma geri çağrısı; `null` ise [openExternalLink] kullanılır.
  final Future<bool> Function(Uri uri)? onOpen;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final linkColor = onBrand ? colors.onBrand : colors.primary;
    final focusColor = onBrand ? colors.onBrand : colors.deep;
    final leading = icon;

    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tf.text.label.copyWith(color: linkColor),
    );

    final content = leading == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TfIcon(leading, size: TfSizes.iconSm, color: linkColor),
              TfGap.w8,
              Flexible(child: text),
            ],
          );

    return TextButton(
      onPressed: () => unawaited(_handlePressed(context)),
      style: ButtonStyle(
        animationDuration: tf.duration(TfMotion.fast),
        mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
        padding: const WidgetStatePropertyAll(TfInsets.navLink),
        minimumSize: const WidgetStatePropertyAll(Size(0, TfSizes.tapTarget)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: TfRadius.smAll),
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStatePropertyAll(linkColor),
        textStyle: WidgetStateProperty.resolveWith((states) {
          final underlined =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          return tf.text.label.copyWith(
            color: linkColor,
            decoration: underlined
                ? TextDecoration.underline
                : TextDecoration.none,
            decorationColor: linkColor,
          );
        }),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(color: focusColor, width: TfSizes.focusRing)
              : BorderSide.none,
        ),
      ),
      child: Semantics(
        link: true,
        label: label,
        child: ExcludeSemantics(child: content),
      ),
    );
  }

  Future<void> _handlePressed(BuildContext context) async {
    final opener = onOpen ?? openExternalLink;
    final opened = await opener(uri);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(context.l10n.linkOpenFailed)),
    );
  }
}
