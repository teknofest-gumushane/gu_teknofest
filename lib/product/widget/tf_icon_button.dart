import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// [TfIconButton]'ın yuvarlak görünümleri ([TfIconButton.tile] dışında).
enum TfIconButtonVariant {
  /// Çerçevesiz, saydam zemin; üzerine gelince hafif zemin.
  plain,

  /// İnce çerçeveli, saydam zemin (koyu bantta `bandLineStrong`, açık
  /// zeminde `borderLight`); üzerine gelince hafif zemin. Ör. çekmeceyi
  /// kapat butonu.
  outlined,

  /// [outlined] gibi, ama dinlenirken de hafif zeminli (koyu bantta
  /// `bandHover`, açık zeminde `primaryTint`). Ör. üst bardaki menü butonu.
  tinted,
}

/// Yalnızca ikon taşıyan yuvarlak ortak buton.
///
/// Çapı [TfSizes.tapTarget]'tır. [label] hem ipucu (`Tooltip`) hem de ekran
/// okuyucu etiketi olarak kullanılır. [onBrand] koyu bant / gradyan zemin
/// içindir; [variant] çerçeve ve zemini seçer.
///
/// [tile] uzay görünümündeki büyük kare karodur (sosyal medya, koyu bant):
/// kenarı [tileSize] ya da verilmezse bulunduğu genişlik
/// ([TfSizes.tapTarget] – [TfSizes.socialTile] arası); hafif beyaz zemin ve
/// ince çerçeve; üzerine gelince zemin `primary`, [TfSizes.cardLift] kadar
/// yükselir ve mavi ışır; odakta beyaz çerçeve. [tile] verilince [onBrand] ve
/// [variant] yok sayılır.
class TfIconButton extends StatelessWidget {
  /// İkon butonu oluşturur. [onPressed] `null` ise devre dışıdır.
  const TfIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.onBrand = false,
    this.variant = TfIconButtonVariant.plain,
    this.tile = false,
    this.tileSize,
    super.key,
  });

  /// Gösterilecek ikon.
  final TfIconData icon;

  /// İpucu ve ekran okuyucu etiketi.
  final String label;

  /// Basılınca çalışır; `null` ise buton devre dışıdır.
  final VoidCallback? onPressed;

  /// Koyu bant / gradyan zemin üstünde mi.
  final bool onBrand;

  /// Çerçeve ve zemin görünümü.
  final TfIconButtonVariant variant;

  /// Koyu bant için büyük kare karo görünümü.
  final bool tile;

  /// Karonun kenarı; `null` ise bulunduğu genişlik (en fazla
  /// [TfSizes.socialTile]).
  final double? tileSize;

  @override
  Widget build(BuildContext context) {
    if (tile) {
      return _TfIconTile(
        icon: icon,
        label: label,
        onPressed: onPressed,
        size: tileSize,
      );
    }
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
    if (states.contains(WidgetState.disabled)) return Colors.transparent;
    final active = _isHoveredOrPressed(states);
    return switch (variant) {
      TfIconButtonVariant.plain =>
        !active
            ? Colors.transparent
            : onBrand
            ? colors.glass
            : colors.surface,
      TfIconButtonVariant.outlined =>
        !active
            ? Colors.transparent
            : onBrand
            ? colors.bandLine
            : colors.primaryTint,
      TfIconButtonVariant.tinted =>
        onBrand
            ? (active ? colors.bandLine : colors.bandHover)
            : (active ? colors.primaryLine : colors.primaryTint),
    };
  }

  Color _foregroundColor(TfColors colors, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      return onBrand ? colors.onBrandSubtle : colors.textSubtle;
    }
    if (onBrand) return colors.onBrand;
    return _isHoveredOrPressed(states) ? colors.primary : colors.deep;
  }

  BorderSide _borderSide(TfColors colors, Set<WidgetState> states) {
    if (states.contains(WidgetState.focused)) {
      final focusColor = onBrand ? colors.onBrand : colors.deep;
      return BorderSide(color: focusColor, width: TfSizes.focusRing);
    }
    if (variant == TfIconButtonVariant.plain) return BorderSide.none;
    return BorderSide(
      color: onBrand ? colors.bandLineStrong : colors.borderLight,
    );
  }
}

class _TfIconTile extends StatefulWidget {
  const _TfIconTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.size,
  });

  final TfIconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double? size;

  @override
  State<_TfIconTile> createState() => _TfIconTileState();
}

class _TfIconTileState extends State<_TfIconTile> {
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _activate() => widget.onPressed?.call();

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final enabled = _enabled;
    final active = enabled && _hovered;
    final focused = enabled && _focused;

    final tile = LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : TfSizes.socialTile;
        final requested = widget.size ?? available;
        final upper = widget.size ?? TfSizes.socialTile;
        final dimension = requested.clamp(
          TfSizes.tapTarget,
          upper < TfSizes.tapTarget ? TfSizes.tapTarget : upper,
        );
        final iconSize = (dimension * TfSizes.socialTileIconFactor).clamp(
          TfSizes.iconMd,
          TfSizes.socialTileIcon,
        );
        return AnimatedContainer(
          duration: tf.duration(TfMotion.base),
          curve: TfMotion.standard,
          width: dimension,
          height: dimension,
          transform: Matrix4.translationValues(
            0,
            active ? -TfSizes.cardLift : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: !enabled
                ? Colors.transparent
                : active
                ? colors.primary
                : colors.bandFill,
            borderRadius: TfRadius.socialTileAll,
            border: Border.all(
              color: focused
                  ? colors.onBrand
                  : !enabled
                  ? colors.bandLine
                  : active
                  ? colors.primary
                  : colors.bandLineStrong,
              width: focused ? TfSizes.focusRing : TfSizes.borderThin,
            ),
            boxShadow: active ? TfShadows.socialTileHover : null,
          ),
          alignment: Alignment.center,
          child: TfIcon(
            widget.icon,
            size: iconSize,
            color: enabled ? colors.onBrand : colors.onBrandSubtle,
          ),
        );
      },
    );

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: enabled ? _activate : null,
      // Sıkı kısıtta (ör. `Expanded`) karo ortalanır, büyümez.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Tooltip(
          message: widget.label,
          excludeFromSemantics: true,
          child: FocusableActionDetector(
            enabled: enabled,
            mouseCursor: enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onShowFocusHighlight: (value) => setState(() => _focused = value),
            // Space ve masaüstü Enter `ActivateIntent`; web'de Enter
            // `ButtonActivateIntent` gönderir. İkisi de bağlanır.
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
                onTap: enabled ? _activate : null,
                child: ExcludeSemantics(child: tile),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
