import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// [TfTag] zemin tonu.
enum TfTagTone {
  /// Açık zemin (varsayılan).
  light,

  /// Uzay görünümü koyu bant: düz etiket mavi hap (`primary` %30 zemin,
  /// %70 kenarlık, beyaz yazı); çip saydam, ince beyaz çerçeveli, seçiliyken
  /// beyaz zemin + deep yazı.
  band,
}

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
    this.tone = TfTagTone.light,
    super.key,
  });

  /// Etiket metni.
  final String label;

  /// Seçilebilir çipte seçili mi.
  final bool selected;

  /// `null` → düz etiket; dolu → seçilebilir çip.
  final VoidCallback? onSelected;

  /// Zemin tonu: açık zemin ya da koyu bant.
  final TfTagTone tone;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    if (onSelected != null) {
      return _TfSelectableTag(
        label: label,
        selected: selected,
        onSelected: onSelected,
        band: tone == TfTagTone.band,
      );
    }
    final tf = context.tf;
    final colors = tf.colors;
    if (tone == TfTagTone.band) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryLine,
          borderRadius: TfRadius.pillAll,
          border: Border.all(color: colors.primaryLineStrong),
        ),
        child: Padding(
          padding: TfInsets.tagBand,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tf.text.caption.copyWith(color: colors.onBrand),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: TfRadius.pillAll,
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: TfInsets.tag,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tf.text.caption.copyWith(color: colors.primary),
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
    required this.band,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final bool band;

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
    final band = widget.band;
    final Color borderColor;
    final Color background;
    final Color foreground;
    if (band) {
      // Koyu bant: odak çerçevesi beyaz; seçili (beyaz) çipte primary.
      borderColor = _focused
          ? (selected ? colors.primary : colors.onBrand)
          : selected
          ? colors.onBrand
          : _hovered
          ? colors.bandLineHover
          : colors.bandLineStrong;
      background = selected ? colors.card : Colors.transparent;
      foreground = selected
          ? colors.deep
          : _hovered || _focused
          ? colors.onBrand
          : colors.onBrandMuted;
    } else {
      borderColor = _focused
          ? colors.deep
          : selected || _hovered
          ? colors.primary
          : colors.border;
      background = selected ? colors.primary : colors.card;
      foreground = selected ? colors.onBrand : colors.deep;
    }

    final pill = AnimatedContainer(
      duration: tf.duration(TfMotion.fast),
      curve: TfMotion.standard,
      padding: TfInsets.chip,
      decoration: BoxDecoration(
        color: background,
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
        style: (band ? tf.text.label : tf.text.bodySmall).copyWith(
          color: foreground,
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
