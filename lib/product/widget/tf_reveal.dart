import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';

/// Çocuğunu görünür alana girdiğinde aşağıdan kaydırarak belirginleştirir.
///
/// Hareket öğe başına **bir kez** oynar ([TfMotion.slow], [TfMotion.standard],
/// [TfSizes.revealOffset]). Hareket azaltma tercihi açıkken
/// (`context.tf.reduceMotion`) çocuk başlangıçtan itibaren yerinde ve tam
/// görünürdür. Görünmezken de ekran okuyucu ve klavye içeriğe ulaşabilir
/// (`FadeTransition.alwaysIncludeSemantics`).
class TfReveal extends StatefulWidget {
  /// Belirme sarmalayıcısı oluşturur.
  const TfReveal({required this.child, super.key});

  /// Belirecek içerik.
  final Widget child;

  @override
  State<TfReveal> createState() => _TfRevealState();
}

class _TfRevealState extends State<TfReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _animation;
  ScrollPosition? _scrollPosition;
  double _viewportHeight = 0;
  bool _revealed = false;
  bool _checkScheduled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: TfMotion.slow);
    _animation = CurvedAnimation(
      parent: _controller,
      curve: TfMotion.standard,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tf = context.tf;
    _viewportHeight = MediaQuery.sizeOf(context).height;
    _controller.duration = tf.duration(TfMotion.slow);
    if (tf.reduceMotion) {
      _detachScrollPosition();
      _revealed = true;
      _controller.value = 1;
      return;
    }
    if (!_revealed) {
      _attachScrollPosition();
      _scheduleVisibilityCheck();
    }
  }

  @override
  void dispose() {
    _detachScrollPosition();
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _attachScrollPosition() {
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (position == _scrollPosition) return;
    _detachScrollPosition();
    _scrollPosition = position;
    _scrollPosition?.addListener(_checkVisibility);
  }

  void _detachScrollPosition() {
    _scrollPosition?.removeListener(_checkVisibility);
    _scrollPosition = null;
  }

  void _scheduleVisibilityCheck() {
    if (_checkScheduled || _revealed) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      _checkVisibility();
    });
  }

  void _checkVisibility() {
    if (!mounted || _revealed) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.hasSize ||
        !renderObject.attached) {
      return;
    }
    final top = renderObject.localToGlobal(Offset.zero).dy;
    if (top < _viewportHeight) {
      _revealed = true;
      _detachScrollPosition();
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _animation,
    alwaysIncludeSemantics: true,
    child: AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, TfSizes.revealOffset * (1 - _animation.value)),
        child: child,
      ),
    ),
  );
}
