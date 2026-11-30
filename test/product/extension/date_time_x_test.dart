import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr'));

  group('TfDateTimeX', () {
    test('UTC anını Türkiye saatine (UTC+3) çevirir ve Türkçe biçimler', () {
      final utc = DateTime.utc(2027, 2, 18, 13);

      expect(utc.inIstanbul, DateTime.utc(2027, 2, 18, 16));
      expect(utc.trLongDate, '18 Şubat 2027');
      expect(utc.trTime, '16:00');
    });

    test('gün sınırını aşan UTC anını ertesi gün olarak gösterir', () {
      final utc = DateTime.utc(2027, 2, 18, 22);

      expect(utc.inIstanbul, DateTime.utc(2027, 2, 19, 1));
      expect(utc.trLongDate, '19 Şubat 2027');
      expect(utc.trTime, '01:00');
    });

    test('yıl sınırını aşan UTC anını yeni yıl olarak gösterir', () {
      final utc = DateTime.utc(2026, 12, 31, 21, 30);

      expect(utc.trLongDate, '1 Ocak 2027');
      expect(utc.trTime, '00:30');
    });

    test('yerel saat dilimi taşıyan DateTime aynı sonucu verir', () {
      final utc = DateTime.utc(2027, 2, 18, 13);
      final local = utc.toLocal();

      expect(local.inIstanbul, utc.inIstanbul);
      expect(local.trLongDate, '18 Şubat 2027');
      expect(local.trTime, '16:00');
    });
  });
}
