import 'package:intl/intl.dart';

/// Sayı biçimlendirme yardımcıları (`intl`, yerel ayar `tr`).
extension TfNumX on double {
  /// 0–1 oranı Türkçe yüzde (ör. %45).
  String get trPercent => NumberFormat.percentPattern('tr').format(this);
}
