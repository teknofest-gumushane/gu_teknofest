import 'package:flutter/widgets.dart';

/// Süsleme katmanı: [painter]'ı bulunduğu alanın tamamına çizer.
///
/// Katman yalnız süslemedir: dokunmayı geçirir (`IgnorePointer`), ekran
/// okuyucudan gizlenir (`ExcludeSemantics`) ve ayrı bir çizim katmanındadır
/// (`RepaintBoundary`); üstündeki içerik değişince yeniden çizilmez.
///
/// Varsayılan olarak durağandır. Hareket isteğe bağlıdır (D-52: hero tam
/// hareket, koyu bantlar yalnız göz kırpma): hareketli ressam
/// `CustomPainter(repaint: …)` ile `TfSpaceBackdrop` saatini dinler, her
/// karede yalnız bu katman yeniden çizilir (widget yeniden kurulmaz); o
/// durumda [willChange] açılır.
class TfDecorLayer extends StatelessWidget {
  /// Katman oluşturur.
  const TfDecorLayer({
    required this.painter,
    this.willChange = false,
    super.key,
  });

  /// Çizimi yapan ressam.
  final CustomPainter painter;

  /// Ressam her karede yeniden çiziyor mu (hareketli süsleme; çizim
  /// katmanının önbelleğe alınmaması için motora ipucu).
  final bool willChange;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox.expand(
          child: CustomPaint(painter: painter, willChange: willChange),
        ),
      ),
    ),
  );
}
