import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_decor_layer.dart';

/// İnce ızgara çizgileri; kenarlara doğru eliptik olarak kaybolur (önizleme
/// `.grid-deco`: merkez yatayda ortada, dikeyde %35'te). Koyu bant içindir;
/// bulunduğu alanı doldurur.
class TfGridPattern extends StatelessWidget {
  /// Izgara deseni oluşturur.
  const TfGridPattern({
    this.cell = TfDecor.gridCell,
    this.color = TfDecor.gridLine,
    super.key,
  });

  /// Hücre kenarı.
  final double cell;

  /// Çizgi rengi.
  final Color color;

  @override
  Widget build(BuildContext context) => TfDecorLayer(
    painter: TfGridPainter(cell: cell, color: color),
  );
}

/// [TfGridPattern] ressamı.
class TfGridPainter extends CustomPainter {
  /// Ressam oluşturur.
  TfGridPainter({required this.cell, required this.color});

  final double cell;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || cell <= 0) return;
    final bounds = Offset.zero & size;
    canvas.saveLayer(bounds, Paint());
    final line = Paint()
      ..color = color
      ..strokeWidth = TfSizes.borderThin;
    for (var x = 0.0; x <= size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = 0.0; y <= size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }

    // Eliptik maske (CSS `radial-gradient(ellipse at 50% 35%, …)`, en uzak
    // köşe): yalnız alfa kullanılır.
    final center = TfDecor.gridMaskCenter.alongSize(size);
    final halfWidth = center.dx > size.width - center.dx
        ? center.dx
        : size.width - center.dx;
    final halfHeight = center.dy > size.height - center.dy
        ? center.dy
        : size.height - center.dy;
    const sqrt2 = 1.4142135623730951;
    final radiusX = halfWidth * sqrt2;
    final radiusY = halfHeight * sqrt2;
    final mask = Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = const RadialGradient(
        colors: [TfDecor.maskSolid, TfDecor.maskSolid, TfDecor.maskClear],
        stops: [0, TfDecor.gridMaskSolidStop, TfDecor.gridMaskFadeStop],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: radiusX));
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(1, radiusY / radiusX)
      ..drawRect(
        Rect.fromCircle(
          center: Offset.zero,
          radius: (size.width + size.height) * (1 + radiusX / radiusY),
        ),
        mask,
      )
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(TfGridPainter oldDelegate) =>
      oldDelegate.cell != cell || oldDelegate.color != color;
}

/// Açık zemin için nokta deseni (önizleme `.dots-deco`). Yerleşimi
/// `TfDecor.aboutDots` / `TfDecor.teamDots` ile verilir.
class TfDotPattern extends StatelessWidget {
  /// Nokta deseni oluşturur.
  const TfDotPattern({
    this.spacing = TfDecor.dotSpacing,
    this.color = TfDecor.dotOnLight,
    super.key,
  });

  /// Noktalar arası mesafe.
  final double spacing;

  /// Nokta rengi.
  final Color color;

  @override
  Widget build(BuildContext context) => TfDecorLayer(
    painter: TfDotPainter(spacing: spacing, color: color),
  );
}

/// [TfDotPattern] ressamı.
class TfDotPainter extends CustomPainter {
  /// Ressam oluşturur.
  TfDotPainter({required this.spacing, required this.color});

  final double spacing;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (spacing <= 0) return;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    final half = spacing / 2;
    for (var x = half; x < size.width; x += spacing) {
      for (var y = half; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), TfDecor.dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(TfDotPainter oldDelegate) =>
      oldDelegate.spacing != spacing || oldDelegate.color != color;
}
