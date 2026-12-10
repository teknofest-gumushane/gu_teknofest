import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// [TfButton] görsel türleri.
enum TfButtonVariant {
  /// Dolgulu birincil buton.
  primary,

  /// Çerçeveli ikincil buton.
  secondary,

  /// Silme gibi geri alınabilir ama tehlikeli işlemler için dolgulu buton.
  danger,
}

/// Hap biçimli ortak buton: [TfButtonVariant.primary] dolgulu,
/// [TfButtonVariant.secondary] çerçeveli görünüm sunar.
///
/// [onBrand] koyu (mor / gradyan) zemin üstündeki odak çerçevesi ve ikincil
/// görünüm renklerini ayarlar. [isLoading] etkinken buton basılamaz ama aktif
/// görünümünü ve genişliğini korur; hareket azaltılmışsa bekleme göstergesi
/// yerine yazı görünür kalır.
class TfButton extends StatelessWidget {
  /// Buton oluşturur. [onPressed] `null` ise devre dışıdır.
  const TfButton({
    required this.label,
    required this.onPressed,
    this.variant = TfButtonVariant.primary,
    this.onBrand = false,
    this.isLoading = false,
    this.icon,
    this.expand = false,
    this.autofocus = false,
    super.key,
  });

  /// Buton metni.
  final String label;

  /// Basılınca çalışır; `null` ise buton devre dışıdır.
  final VoidCallback? onPressed;

  /// Birincil (dolgulu) ya da ikincil (çerçeveli) görünüm.
  final TfButtonVariant variant;

  /// Mor / gradyan zemin üstünde mi (odak çerçevesi ve ikincil renkler için).
  final bool onBrand;

  /// İşlem sürerken bekleme göstergesi gösterir ve basmayı engeller.
  final bool isLoading;

  /// İsteğe bağlı öndeki ikon.
  final TfIconData? icon;

  /// Bulunduğu alanın tüm genişliğini kaplasın mı.
  final bool expand;

  /// Ekran açılınca odağı bu butona verir (ör. onay penceresinde Vazgeç).
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final content = _buildContent();
    final showSpinner = isLoading && !tf.reduceMotion;

    final button = FilledButton(
      onPressed: effectiveOnPressed,
      autofocus: autofocus,
      style: ButtonStyle(
        animationDuration: tf.duration(TfMotion.fast),
        padding: const WidgetStatePropertyAll(TfInsets.button),
        minimumSize: const WidgetStatePropertyAll(Size(0, TfSizes.tapTarget)),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        textStyle: WidgetStatePropertyAll(tf.text.label),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => _foregroundColor(colors, states),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => _backgroundColor(colors, states),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => _borderSide(colors, states),
        ),
      ),
      child: isLoading
          ? Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: !showSpinner,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: content,
                ),
                if (showSpinner)
                  SizedBox.square(
                    dimension: TfSizes.buttonSpinner,
                    child: CircularProgressIndicator(
                      strokeWidth: TfSizes.buttonSpinnerStroke,
                      color: _spinnerColor(colors),
                    ),
                  ),
              ],
            )
          : content,
    );

    final widget = isLoading
        ? Semantics(
            button: true,
            enabled: false,
            label: l10n.buttonLoadingSemantics(label),
            excludeSemantics: true,
            child: button,
          )
        : button;

    return expand ? SizedBox(width: double.infinity, child: widget) : widget;
  }

  Widget _buildContent() {
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    final leading = icon;
    if (leading == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TfIcon(leading, size: TfSizes.iconSm),
        TfGap.w8,
        Flexible(child: text),
      ],
    );
  }

  bool _isDisabled(Set<WidgetState> states) =>
      !isLoading && states.contains(WidgetState.disabled);

  bool _isHoveredOrPressed(Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.pressed);

  Color _backgroundColor(TfColors colors, Set<WidgetState> states) {
    final disabled = _isDisabled(states);
    final active = _isHoveredOrPressed(states);
    return switch (variant) {
      TfButtonVariant.primary =>
        disabled
            ? colors.textSubtle
            : active
            ? colors.accent
            : colors.primary,
      TfButtonVariant.danger =>
        disabled
            ? colors.textSubtle
            : active
            ? colors.accent
            : colors.danger,
      TfButtonVariant.secondary =>
        onBrand && !disabled && active ? colors.glass : Colors.transparent,
    };
  }

  Color _foregroundColor(TfColors colors, Set<WidgetState> states) {
    final disabled = _isDisabled(states);
    final active = _isHoveredOrPressed(states);
    return switch (variant) {
      TfButtonVariant.primary => colors.onBrand,
      TfButtonVariant.danger => colors.onBrand,
      TfButtonVariant.secondary =>
        onBrand
            ? (disabled ? colors.onBrandMuted : colors.onBrand)
            : disabled
            ? colors.textSubtle
            : active
            ? colors.accent
            : colors.primary,
    };
  }

  BorderSide _borderSide(TfColors colors, Set<WidgetState> states) {
    final focusColor = onBrand ? colors.onBrand : colors.deep;
    if (states.contains(WidgetState.focused)) {
      return BorderSide(color: focusColor, width: TfSizes.focusRing);
    }
    if (variant != TfButtonVariant.secondary) return BorderSide.none;

    final disabled = _isDisabled(states);
    final active = _isHoveredOrPressed(states);
    final borderColor = onBrand
        ? (disabled ? colors.onBrandMuted : colors.onBrand)
        : disabled
        ? colors.textSubtle
        : active
        ? colors.accent
        : colors.primary;
    return BorderSide(color: borderColor);
  }

  Color _spinnerColor(TfColors colors) =>
      variant != TfButtonVariant.secondary || onBrand
      ? colors.onBrand
      : colors.primary;
}
