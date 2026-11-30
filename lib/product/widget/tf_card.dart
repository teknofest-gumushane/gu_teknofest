import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';

/// Ortak kart: açık zeminde beyaz, mor / gradyan zeminde cam görünümlü.
///
/// [onTap] verilirse tıklanabilir olur: üzerine gelince [TfSizes.cardLift]
/// kadar yükselir, Tab ile odaklanır, Enter ve Space ile çalışır, odakta
/// çerçevesi belirginleşir ve ekran okuyucuya buton olarak bildirilir.
/// [onTap] yoksa yalnızca bir kaptır.
///
/// Tıklanabilir kartın içeriği ekran okuyucudan gizlenir (kart tek bir
/// butondur, etiketi [semanticLabel]); kartın içine ayrıca tıklanabilir öğe
/// konmaz.
///
/// İçerik kartın köşelerine göre kırpılır; kartın üstüne dayanan bir görsel
/// için [padding] `EdgeInsets.zero` verilir.
class TfCard extends StatefulWidget {
  /// Kart oluşturur. [onTap] verilirse [semanticLabel] de verilmelidir.
  const TfCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.glass = false,
    this.padding = TfInsets.all24,
    super.key,
  }) : assert(
         onTap == null || semanticLabel != null,
         'Tıklanabilir kartın ekran okuyucu etiketi olmalı.',
       );

  /// Kartın içeriği.
  final Widget child;

  /// Karta basılınca çalışır; `null` ise kart tıklanamaz.
  final VoidCallback? onTap;

  /// Tıklanabilir kartın ekran okuyucu etiketi.
  final String? semanticLabel;

  /// Mor / gradyan zemin için cam görünümü (gölgesiz).
  final bool glass;

  /// İç boşluk.
  final EdgeInsetsGeometry padding;

  @override
  State<TfCard> createState() => _TfCardState();
}

class _TfCardState extends State<TfCard> {
  bool _hovered = false;
  bool _focused = false;

  bool get _interactive => widget.onTap != null;

  void _activate() => widget.onTap?.call();

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final lifted = _interactive && _hovered;
    final focused = _interactive && _focused;

    final card = AnimatedContainer(
      duration: tf.duration(TfMotion.fast),
      curve: TfMotion.standard,
      transform: Matrix4.translationValues(
        0,
        lifted ? -TfSizes.cardLift : 0,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: widget.glass ? colors.glass : colors.card,
        borderRadius: TfRadius.lgAll,
        boxShadow: widget.glass ? null : TfShadows.soft,
      ),
      // Kenarlık içeriğin üstüne çizilir: kartın üstüne dayanan görsel
      // kenarlığı örtmez.
      foregroundDecoration: BoxDecoration(
        borderRadius: TfRadius.lgAll,
        border: Border.all(
          color: focused
              ? colors.primary
              : widget.glass
              ? colors.glassBorder
              : colors.border,
          width: focused ? TfSizes.focusRing : TfSizes.borderThin,
        ),
      ),
      padding: widget.padding,
      // Tıklanabilir kart ekran okuyucuya tek bir buton olarak, yalnızca
      // [semanticLabel] ile bildirilir; içeriği ayrıca okunmaz.
      child: _interactive
          ? ExcludeSemantics(child: widget.child)
          : widget.child,
    );

    if (!_interactive) return card;

    return Semantics(
      container: true,
      button: true,
      label: widget.semanticLabel,
      onTap: _activate,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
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
        // Üzerine gelme odak vurgusu kipinden bağımsız izlenir (dokunmatik
        // kipte de fare ile gelinince yükselir).
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Dokunma eylemi yukarıdaki Semantics düğümünde; ikinci bir
            // dokunulabilir düğüm oluşmasın.
            excludeFromSemantics: true,
            onTap: _activate,
            child: card,
          ),
        ),
      ),
    );
  }
}
