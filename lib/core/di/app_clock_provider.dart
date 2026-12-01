import 'package:get_it/get_it.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'app_clock_provider.g.dart';

/// Uygulama saati (GetIt'teki [AppClock]). Widget'lar saate bununla erişir;
/// view ve widget dosyalarında `GetIt` kullanılmaz. Testte
/// `setUpTestDependencies(clock: …)` ile sabitlenir.
@riverpod
AppClock appClock(Ref ref) => GetIt.I<AppClock>();

/// Türkiye saatine göre içinde bulunulan yıl (D-34): 31 Aralık 21:00 UTC'den
/// sonra yeni yıl başlar.
@riverpod
int currentYear(Ref ref) {
  final clock = ref.watch(appClockProvider);
  return int.parse(clock.istanbulDay(clock.nowUtc()).substring(0, 4));
}
