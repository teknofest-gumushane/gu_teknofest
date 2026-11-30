import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// Yalnızca ikon taşıyan yuvarlak ortak buton.
///
/// Çapı [TfSizes.tapTarget]'tır. [label] hem ipucu (`Tooltip`) hem de ekran
/// okuyucu etiketi olarak kullanılır. [onBrand] koyu (mor / gradyan) zemin
/// içindir; [filled] dolgulu (sosyal medya butonları gibi) görünüm verir.
class TfIconButton extends StatelessWidget {
  /// İkon butonu oluşturur. [onPressed] `null` ise devre dışıdır.
  const TfIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.onBrand = false,
    this.filled = false,
    super.key,
  });

  /// Gösterilecek ikon.
  final TfIconData icon;

  /// İpucu ve ekran okuyucu etiketi.
  final String label;

  /// Basılınca çalışır; `null` ise buton devre dışıdır.
  final VoidCallback? onPressed;

  /// Mor / gradyan zemin üstünde mi.
  final bool onBrand;

  /// Dolgulu yuvarlak görünüm (ör. sosyal medya butonları).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        animationDuration: tf.duration(TfMotion.fast),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        minimumSize: const WidgetStatePropertyAll(
          Size.square(TfSizes.tapTarget),
        ),
        fixedSize: const WidgetStatePropertyAll(
          Size.square(TfSizes.tapTarget),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const WidgetStatePropertyAll(CircleBorder()),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => _backgroundColor(colors, states),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => _foregroundColor(colors, states),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => _borderSide(colors, states),
        ),
      ),
      child: Tooltip(
        message: label,
        child: Semantics(
          label: label,
          child: SizedBox.expand(
            child: Center(child: ExcludeSemantics(child: TfIcon(icon))),
          ),
        ),
      ),
    );
  }

  bool _isHoveredOrPressed(Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.pressed);

  Color _backgroundColor(TfColors colors, Set<WidgetState> states) {
    final disabled = states.contains(WidgetState.disabled);
    final active = _isHoveredOrPressed(states);
    if (filled) {
      if (disabled) return colors.divider;
      return active ? colors.accent : colors.primary;
    }
    if (disabled || !active) return Colors.transparent;
    return onBrand ? colors.glass : colors.surface;
  }

  Color _foregroundColor(TfColors colors, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return colors.textSubtle;
    if (filled || onBrand) return colors.onBrand;
    return _isHoveredOrPressed(states) ? colors.primary : colors.deep;
  }

  BorderSide _borderSide(TfColors colors, Set<WidgetState> states) {
    if (!states.contains(WidgetState.focused)) return BorderSide.none;
    final focusColor = onBrand ? colors.onBrand : colors.deep;
    return BorderSide(color: focusColor, width: TfSizes.focusRing);
  }
}
