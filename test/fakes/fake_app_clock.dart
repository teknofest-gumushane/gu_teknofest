import 'package:tf_data/tf_data.dart';

/// Hep aynı anı söyleyen saat. Testler sistem saatine bağlı kalmasın diye
/// kullanılır (D-34).
///
/// Gün hesapları ([istanbulDayKey], [istanbulDay], [istanbulStartOfDay])
/// verilen ana bağlı saf hesaplardır; `SystemAppClock`'a devredilir.
final class FakeAppClock implements AppClock {
  /// [now] verilmezse [defaultNow] kullanılır.
  FakeAppClock([DateTime? now]) : _now = (now ?? defaultNow).toUtc();

  /// Varsayılan an. Sahte verideki tek yaklaşan etkinlik (`e01`,
  /// 2027-02-18) bu ana göre "yaklaşan"dır.
  static final DateTime defaultNow = DateTime.utc(2026, 11, 15, 9);

  static const AppClock _system = SystemAppClock();

  final DateTime _now;

  @override
  DateTime nowUtc() => _now;

  @override
  String istanbulDayKey(DateTime utc) => _system.istanbulDayKey(utc);

  @override
  String istanbulDay(DateTime utc) => _system.istanbulDay(utc);

  @override
  DateTime istanbulStartOfDay(DateTime utc) => _system.istanbulStartOfDay(utc);
}
