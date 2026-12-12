import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_motion.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';

/// Ara sıra geçen kayan yıldız (yalnız hero, D-52): her
/// [TfMotion.shootingStarInterval] döngüsünün sonunda
/// [TfMotion.shootingStarDuration] boyunca kısa, çapraz, beyazdan saydama
/// inen bir çizgi alanın üst kısmından aşağı doğru kayar.
///
/// Zamanı üstteki [TfSpaceBackdrop] saatinden alır; saat yoksa (hareket
/// azaltma açık) ya da arka plan yalnız göz kırpma kipindeyse
/// ([TfSpaceMotion.twinkle], koyu bantlar) hiçbir şey çizmez. Rastgelelik
/// yoktur: başlangıç noktası döngü sırasından türetilir. Bulunduğu alanı
/// doldurur.
class TfShootingStar extends StatelessWidget {
  /// Kayan yıldız katmanı oluşturur.
  const TfShootingStar({super.key});

  @override
  Widget build(BuildContext context) {
    final clock = TfSpaceBackdrop.fullMotionClockOf(context);
    if (clock == null) return const SizedBox.shrink();
    return TfDecorLayer(
      willChange: true,
      painter: TfShootingStarPainter(clock: clock),
    );
  }
}

/// [TfShootingStar] ressamı.
class TfShootingStarPainter extends CustomPainter {
  /// Ressam oluşturur; [clock] (saniye) her değişince yeniden çizer.
  TfShootingStarPainter({required this.clock}) : super(repaint: clock);

  /// Hareket saati (saniye).
  final ValueListenable<double> clock;

  static final double _intervalSeconds =
      TfMotion.shootingStarInterval.inMicroseconds /
      Duration.microsecondsPerSecond;
  static final double _durationSeconds =
      TfMotion.shootingStarDuration.inMicroseconds /
      Duration.microsecondsPerSecond;

  /// [seconds] anında [size] alanındaki çizgi: baş ve kuyruk noktaları ile
  /// opaklık; o an kayan yıldız yoksa `null`. Çizim ve test aynı hesabı
  /// kullanır.
  static ({Offset head, Offset tail, double opacity})? streakAt(
    Size size,
    double seconds,
  ) {
    if (seconds < 0) return null;
    final cycle = (seconds / _intervalSeconds).floor();
    final local = seconds - cycle * _intervalSeconds;
    final start = _intervalSeconds - _durationSeconds;
    if (local < start) return null;
    final progress = (local - start) / _durationSeconds;

    final order = cycle + 1;
    final fx = (order * TfDecor.twinklePhaseStep) % 1;
    final fy =
        (order * TfDecor.twinklePhaseStep * TfDecor.twinklePhaseStep) % 1;
    const area = TfDecor.shootingStarStartArea;
    final origin = Offset(
      size.width * (area.left + area.width * fx),
      size.height * (area.top + area.height * fy),
    );
    final direction = Offset(
      math.cos(TfDecor.shootingStarAngle),
      math.sin(TfDecor.shootingStarAngle),
    );
    final travelled = TfDecor.shootingStarTravel * progress;
    final head = origin + direction * travelled;
    final tailLength = math.min(TfDecor.shootingStarLength, travelled);
    return (
      head: head,
      tail: head - direction * tailLength,
      opacity: math.sin(progress * math.pi) * TfDecor.shootingStarOpacity,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final streak = streakAt(size, clock.value);
    if (streak == null || streak.head == streak.tail) return;
    final paint = Paint()
      ..isAntiAlias = true
      ..strokeWidth = TfDecor.shootingStarWidth
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(streak.head, streak.tail, [
        TfDecor.star.withValues(alpha: streak.opacity),
        TfDecor.shootingStarTail,
      ]);
    canvas.drawLine(streak.tail, streak.head, paint);
  }

  @override
  bool shouldRepaint(TfShootingStarPainter oldDelegate) =>
      oldDelegate.clock != clock;
}
