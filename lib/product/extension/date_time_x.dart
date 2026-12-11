import 'package:intl/intl.dart';
import 'package:tf_data/tf_data.dart';

/// Türkiye saatine (UTC+3) göre tarih ve saat biçimlendirme yardımcıları (D-34).
///
/// Cihazın saat diliminden bağımsız çalışır: önce UTC'ye çevirir, sonra
/// [Limits.istanbulUtcOffset] ekler.
abstract final class TfDateTimeX {
  /// İstanbul duvar saatini UTC anına çevirir.
  static DateTime istanbulToUtc(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) => DateTime.utc(year, month, day, hour, minute).subtract(
    Limits.istanbulUtcOffset,
  );
}

extension TfDateTimeFormattingX on DateTime {
  /// Türkiye saatindeki (UTC+3) duvar saati alanlarını taşıyan [DateTime].
  ///
  /// Yalnızca takvim ve saat biçimlendirmesi ([trLongDate], [trTime]) içindir;
  /// `isUtc` değeri `true` kalarak +3 saat kaydırıldığı için epoch veya
  /// `EventModel.isUpcomingAt` karşılaştırmalarında kullanılmamalıdır.
  DateTime get inIstanbul => toUtc().add(Limits.istanbulUtcOffset);

  /// `"18 Şubat 2027"` biçiminde Türkiye saatiyle uzun tarih.
  String get trLongDate => DateFormat('d MMMM y', 'tr').format(inIstanbul);

  /// `"16:00"` biçiminde Türkiye saatiyle 24 saatlik saat.
  String get trTime => DateFormat('HH:mm', 'tr').format(inIstanbul);
}
