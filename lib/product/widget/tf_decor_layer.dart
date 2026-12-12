import 'package:flutter/widgets.dart';

/// Süsleme katmanı: [painter]'ı bulunduğu alanın tamamına çizer.
///
/// Katman yalnız süslemedir: dokunmayı geçirir (`IgnorePointer`), ekran
/// okuyucudan gizlenir (`ExcludeSemantics`) ve ayrı bir çizim katmanındadır
/// (`RepaintBoundary`); üstündeki içerik değişince yeniden çizilmez. Sürekli
/// hareket yoktur (D-13).
class TfDecorLayer extends StatelessWidget {
  /// Katman oluşturur.
  const TfDecorLayer({required this.painter, super.key});

  /// Çizimi yapan ressam.
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox.expand(child: CustomPaint(painter: painter)),
      ),
    ),
  );
}
