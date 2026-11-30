import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';

/// Hap biçimli etiket.
///
/// [onSelected] yoksa düz etikettir (ör. proje etiketi): odaklanmaz,
/// basılamaz. [onSelected] verilirse seçilebilir çiptir (ör. filtre):
/// Tab ile odaklanır, Enter ve Space ile çalışır, seçili hali ekran
/// okuyucuya bildirilir. Görünen hap küçüktür; dokunma alanı en az
/// [TfSizes.tapTarget] yüksekliğindedir.
class TfTag extends StatelessWidget {
  /// Etiket oluşturur.
  const TfTag({
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onBrand = false,
    super.key,
  });

  /// Etiket metni.
  final String label;

  /// Seçilebilir çipte seçili mi.
  final bool selected;

  /// `null` → düz etiket; dolu → seçilebilir çip.
  final VoidCallback? onSelected;

  /// Mor / gradyan zemin için düz etiket görünümü.
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    if (onSelected != null) {
      return _TfSelectableTag(
        label: label,
        selected: selected,
        onSelected: onSelected,
      );
    }
    final tf = context.tf;
    final colors = tf.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: onBrand ? colors.glass : colors.surface,
        borderRadius: TfRadius.pillAll,
        border: Border.all(
          color: onBrand ? colors.glassBorder : colors.border,
        ),
      ),
      child: Padding(
        padding: TfInsets.tag,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tf.text.caption.copyWith(
            color: onBrand ? colors.onBrand : colors.primary,
          ),
        ),
      ),
    );
  }
}

class _TfSelectableTag extends StatefulWidget {
  const _TfSelectableTag({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  State<_TfSelectableTag> createState() => _TfSelectableTagState();
}

class _TfSelectableTagState extends State<_TfSelectableTag> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final selected = widget.selected;
    final borderColor = _focused
        ? colors.deep
        : selected || _hovered
        ? colors.primary
        : colors.border;

    final pill = AnimatedContainer(
      duration: tf.duration(TfMotion.fast),
      curve: TfMotion.standard,
      padding: TfInsets.chip,
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.card,
        borderRadius: TfRadius.pillAll,
        border: Border.all(
          color: borderColor,
          width: _focused ? TfSizes.focusRing : TfSizes.borderThin,
        ),
      ),
      child: Text(
        widget.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tf.text.bodySmall.copyWith(
          color: selected ? colors.onBrand : colors.deep,
        ),
      ),
    );

    void activate() => widget.onSelected();

    // Ekran okuyucu: tek düğüm (buton, seçili durumu, etiket, dokunma). Odak
    // bayrakları FocusableActionDetector'dan gelir; yalnızca görünen metin
    // dışarıda bırakılır.
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: widget.label,
      onTap: activate,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        // Space ve masaüstü Enter `ActivateIntent`; web'de Enter
        // `ButtonActivateIntent` gönderir. İkisi de bağlanır.
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              activate();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: activate,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: TfSizes.tapTarget),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              // Üzerine gelme görünen hapa bağlı; dokunma alanı daha yüksek.
              child: MouseRegion(
                onEnter: (_) => setState(() => _hovered = true),
                onExit: (_) => setState(() => _hovered = false),
                child: ExcludeSemantics(child: pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
