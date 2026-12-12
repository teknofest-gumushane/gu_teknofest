import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';

/// [source] yolunu [TfDecor.dashLength] çizgi ve [TfDecor.dashGap] boşlukla
/// kesikli yola çevirir (CSS `dashed`). Kesikli halka, çizgi ve çerçevelerin
/// tek çizim kuralı budur.
Path dashPath(Path source) {
  final dashed = Path();
  for (final metric in source.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final end = distance + TfDecor.dashLength;
      dashed.addPath(
        metric.extractPath(distance, end < metric.length ? end : metric.length),
        Offset.zero,
      );
      distance = end + TfDecor.dashGap;
    }
  }
  return dashed;
}

/// Yatay kesikli çizgi süslemesi: bulunduğu kutuyu doldurur, çizgiyi üstten
/// [top] uzaklıkta, iki yandan kutu genişliğinin [insetFactor] oranı kadar
/// içeride çizer. Rengi kesikli halkalarınkidir ([onLight] ise
/// `TfDecor.ringOnLightDashed`, değilse `TfDecor.ringOnDarkDashed`).
/// Süslemedir ([TfDecorLayer]): dokunmayı geçirir, ekran okuyucudan gizlidir.
class TfDashedLine extends StatelessWidget {
  /// Çizgiyi oluşturur.
  const TfDashedLine({
    required this.top,
    this.insetFactor = 0,
    this.onLight = true,
    super.key,
  });

  /// Çizginin kutunun üstünden uzaklığı.
  final double top;

  /// İki yandaki girinti, kutu genişliğine oranla (0–0.5).
  final double insetFactor;

  /// Açık zemin tonu.
  final bool onLight;

  @override
  Widget build(BuildContext context) => TfDecorLayer(
    painter: TfDashedLinePainter(
      color: onLight ? TfDecor.ringOnLightDashed : TfDecor.ringOnDarkDashed,
      top: top,
      insetFactor: insetFactor,
    ),
  );
}

/// [TfDashedLine] ressamı.
class TfDashedLinePainter extends CustomPainter {
  /// Ressamı oluşturur.
  const TfDashedLinePainter({
    required this.color,
    required this.top,
    required this.insetFactor,
  });

  /// Çizgi rengi.
  final Color color;

  /// Çizginin üstten uzaklığı.
  final double top;

  /// İki yandaki girinti oranı.
  final double insetFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.width * insetFactor;
    final line = Path()
      ..moveTo(inset, top)
      ..lineTo(size.width - inset, top);
    canvas.drawPath(
      dashPath(line),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = TfSizes.borderThin,
    );
  }

  @override
  bool shouldRepaint(TfDashedLinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.top != top ||
      oldDelegate.insetFactor != insetFactor;
}

/// [child]'ın çevresine köşeleri [radius] yuvarlatılmış ince kesikli çerçeve
/// çizer (CSS `1px dashed`). Çerçeve süslemedir ([TfDecorLayer]); [child]
/// boyutu belirler, ekran okuyucu ve dokunma [child]'a gider.
class TfDashedBorder extends StatelessWidget {
  /// Çerçeveyi oluşturur.
  const TfDashedBorder({
    required this.color,
    required this.radius,
    required this.child,
    super.key,
  });

  /// Çerçeve rengi.
  final Color color;

  /// Köşe yarıçapı.
  final double radius;

  /// Çerçevenin içindeki içerik.
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: TfDecorLayer(
          painter: TfDashedBorderPainter(color: color, radius: radius),
        ),
      ),
      child,
    ],
  );
}

/// [TfDashedBorder] ressamı.
class TfDashedBorderPainter extends CustomPainter {
  /// Ressamı oluşturur.
  const TfDashedBorderPainter({required this.color, required this.radius});

  /// Çerçeve rengi.
  final Color color;

  /// Köşe yarıçapı.
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = TfSizes.borderThin;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas.drawPath(
      dashPath(path),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(TfDashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
