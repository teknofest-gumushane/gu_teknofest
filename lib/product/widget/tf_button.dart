import 'package:flutter/scheduler.dart';
import 'package:gu_teknofest/product/extension/build_context_l10n_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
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

  /// Koyu bant üstünde beyaz dolgulu buton: yazı deep; üzerine gelince zemin
  /// accent, yazı beyaz (katılım paneli "Ekibe Katıl").
  light,

  /// Koyu bant üstünde saydam, ince beyaz çerçeveli buton (hayalet): üzerine
  /// gelince hafif beyaz zemin ve belirgin çerçeve.
  ghost,

  /// Açık zeminde saydam, `primary` %30 çerçeveli buton; yazı deep, üzerine
  /// gelince hafif mavi zemin ve `primary` çerçeve.
  outline,
}

/// [TfButton] ölçüsü.
enum TfButtonSize {
  /// En az [TfSizes.tapTarget] yükseklik, `label` yazısı (varsayılan).
  medium,

  /// En az [TfSizes.buttonHeightLarge] yükseklik, `labelLarge` yazısı, geniş
  /// iç boşluk (hero, katılım paneli).
  large,
}

/// Hap biçimli ortak buton: [TfButtonVariant.primary] dolgulu,
/// [TfButtonVariant.secondary] çerçeveli görünüm sunar; koyu bantlar için
/// [TfButtonVariant.light] ve [TfButtonVariant.ghost], açık zemin için
/// [TfButtonVariant.outline] vardır.
///
/// [onBrand] koyu bant / gradyan zemin üstündeki odak çerçevesi ve ikincil
/// görünüm renklerini ayarlar. [isLoading] etkinken buton basılamaz ama aktif
/// görünümünü ve genişliğini korur; hareket azaltılmışsa bekleme göstergesi
/// yerine yazı görünür kalır.
///
/// [trailingIcon] yazının sağındaki ikondur (ör. ileri ok); üzerine gelince
/// [TfSizes.iconNudge] kadar sağa kayar. [glow] birincil butona mavi ışıma
/// verir (üzerine gelince kırmızı).
class TfButton extends StatefulWidget {
  /// Buton oluşturur. [onPressed] `null` ise devre dışıdır.
  const TfButton({
    required this.label,
    required this.onPressed,
    this.variant = TfButtonVariant.primary,
    this.size = TfButtonSize.medium,
    this.onBrand = false,
    this.isLoading = false,
    this.icon,
    this.trailingIcon,
    this.glow = false,
    this.expand = false,
    this.autofocus = false,
    super.key,
  });

  /// Buton metni.
  final String label;

  /// Basılınca çalışır; `null` ise buton devre dışıdır.
  final VoidCallback? onPressed;

  /// Görünüm türü.
  final TfButtonVariant variant;

  /// Ölçü.
  final TfButtonSize size;

  /// Koyu bant / gradyan zemin üstünde mi (odak çerçevesi ve ikincil renkler için).
  final bool onBrand;

  /// İşlem sürerken bekleme göstergesi gösterir ve basmayı engeller.
  final bool isLoading;

  /// İsteğe bağlı öndeki ikon.
  final TfIconData? icon;

  /// İsteğe bağlı arkadaki ikon (üzerine gelince sağa kayar).
  final TfIconData? trailingIcon;

  /// Birincil butonda mavi ışıma (üzerine gelince kırmızı).
  final bool glow;

  /// Bulunduğu alanın tüm genişliğini kaplasın mı.
  final bool expand;

  /// Ekran açılınca odağı bu butona verir (ör. onay penceresinde Vazgeç).
  final bool autofocus;

  @override
  State<TfButton> createState() => _TfButtonState();
}

class _TfButtonState extends State<TfButton> {
  final WidgetStatesController _states = WidgetStatesController();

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

  bool _hoveredCache = false;

  // Yalnız üzerine gelme değişince yeniden çizilir (ışıma, ok kayması).
  // FilledButton devre dışı durumunu çizim sırasında günceller; o anda
  // setState çağrılamaz, bir sonraki kareye ertelenir.
  void _onStatesChanged() {
    final hovered = _hovered;
    if (hovered == _hoveredCache) return;
    _hoveredCache = hovered;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    if (mounted) setState(() {});
  }

  TfButtonVariant get _variant => widget.variant;

  bool get _large => widget.size == TfButtonSize.large;

  bool get _hovered =>
      _states.value.contains(WidgetState.hovered) ||
      _states.value.contains(WidgetState.pressed);

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final l10n = context.l10n;
    final isLoading = widget.isLoading;
    final effectiveOnPressed = isLoading ? null : widget.onPressed;
    final content = _buildContent(context);
    final showSpinner = isLoading && !tf.reduceMotion;

    final button = FilledButton(
      onPressed: effectiveOnPressed,
      autofocus: widget.autofocus,
      statesController: _states,
      style: ButtonStyle(
        animationDuration: tf.duration(TfMotion.fast),
        padding: WidgetStatePropertyAll(
          _large ? TfInsets.buttonLarge : TfInsets.button,
        ),
        minimumSize: WidgetStatePropertyAll(
          Size(0, _large ? TfSizes.buttonHeightLarge : TfSizes.tapTarget),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        textStyle: WidgetStatePropertyAll(
          _large ? tf.text.labelLarge : tf.text.label,
        ),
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

    final glowing =
        widget.glow &&
        effectiveOnPressed != null &&
        _variant == TfButtonVariant.primary;
    final decorated = glowing
        ? AnimatedContainer(
            duration: tf.duration(TfMotion.fast),
            curve: TfMotion.standard,
            decoration: BoxDecoration(
              borderRadius: TfRadius.pillAll,
              boxShadow: _hovered
                  ? TfShadows.buttonAccent
                  : TfShadows.buttonPrimary,
            ),
            child: button,
          )
        : button;

    final semantic = isLoading
        ? Semantics(
            button: true,
            enabled: false,
            label: l10n.buttonLoadingSemantics(widget.label),
            excludeSemantics: true,
            child: decorated,
          )
        : decorated;

    return widget.expand
        ? SizedBox(width: double.infinity, child: semantic)
        : semantic;
  }

  Widget _buildContent(BuildContext context) {
    final text = Text(
      widget.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final leading = widget.icon;
    final trailing = widget.trailingIcon;
    if (leading == null && trailing == null) return text;
    final iconSize = _large ? TfSizes.buttonIconLarge : TfSizes.iconSm;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[TfIcon(leading, size: iconSize), TfGap.w8],
        Flexible(child: text),
        if (trailing != null) ...[
          TfGap.w8,
          AnimatedContainer(
            key: const ValueKey('tf-button-trailing-icon'),
            duration: context.tf.duration(TfMotion.fast),
            curve: TfMotion.standard,
            transform: Matrix4.translationValues(
              _hovered && widget.onPressed != null ? TfSizes.iconNudge : 0,
              0,
              0,
            ),
            child: TfIcon(trailing, size: iconSize),
          ),
        ],
      ],
    );
  }

  bool _isDisabled(Set<WidgetState> states) =>
      !widget.isLoading && states.contains(WidgetState.disabled);

  bool _isHoveredOrPressed(Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.pressed);

  Color _backgroundColor(TfColors colors, Set<WidgetState> states) {
    final disabled = _isDisabled(states);
    final active = _isHoveredOrPressed(states);
    return switch (_variant) {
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
        widget.onBrand && !disabled && active
            ? colors.glass
            : Colors.transparent,
      TfButtonVariant.light =>
        disabled
            ? colors.bandLineStrong
            : active
            ? colors.accent
            : colors.card,
      TfButtonVariant.ghost =>
        !disabled && active ? colors.bandHover : Colors.transparent,
      TfButtonVariant.outline =>
        !disabled && active ? colors.primaryTint : Colors.transparent,
    };
  }

  Color _foregroundColor(TfColors colors, Set<WidgetState> states) {
    final disabled = _isDisabled(states);
    final active = _isHoveredOrPressed(states);
    return switch (_variant) {
      TfButtonVariant.primary => colors.onBrand,
      TfButtonVariant.danger => colors.onBrand,
      TfButtonVariant.secondary =>
        widget.onBrand
            ? (disabled ? colors.onBrandMuted : colors.onBrand)
            : disabled
            ? colors.textSubtle
            : active
            ? colors.accent
            : colors.primary,
      TfButtonVariant.light =>
        disabled
            ? colors.onBrandSubtle
            : active
            ? colors.onBrand
            : colors.deep,
      TfButtonVariant.ghost => disabled ? colors.onBrandSubtle : colors.onBrand,
      TfButtonVariant.outline => disabled ? colors.textSubtle : colors.deep,
    };
  }

  BorderSide _borderSide(TfColors colors, Set<WidgetState> states) {
    if (states.contains(WidgetState.focused)) {
      final focusColor = switch (_variant) {
        TfButtonVariant.ghost => colors.onBrand,
        TfButtonVariant.light || TfButtonVariant.outline => colors.deep,
        _ => widget.onBrand ? colors.onBrand : colors.deep,
      };
      return BorderSide(color: focusColor, width: TfSizes.focusRing);
    }
    final disabled = _isDisabled(states);
    final active = _isHoveredOrPressed(states);
    switch (_variant) {
      case TfButtonVariant.primary:
      case TfButtonVariant.danger:
      case TfButtonVariant.light:
        return BorderSide.none;
      case TfButtonVariant.ghost:
        return BorderSide(
          color: disabled
              ? colors.bandLine
              : active
              ? colors.bandLineHover
              : colors.bandLineStrong,
        );
      case TfButtonVariant.outline:
        return BorderSide(
          color: disabled
              ? colors.border
              : active
              ? colors.primary
              : colors.primaryLine,
        );
      case TfButtonVariant.secondary:
        final borderColor = widget.onBrand
            ? (disabled ? colors.onBrandMuted : colors.onBrand)
            : disabled
            ? colors.textSubtle
            : active
            ? colors.accent
            : colors.primary;
        return BorderSide(color: borderColor);
    }
  }

  Color _spinnerColor(TfColors colors) => switch (_variant) {
    TfButtonVariant.primary || TfButtonVariant.danger => colors.onBrand,
    TfButtonVariant.ghost => colors.onBrand,
    TfButtonVariant.light || TfButtonVariant.outline => colors.deep,
    TfButtonVariant.secondary =>
      widget.onBrand ? colors.onBrand : colors.primary,
  };
}
