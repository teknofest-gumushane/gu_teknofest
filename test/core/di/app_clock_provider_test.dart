import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/core/di/app_clock_provider.dart';

import '../../fakes/fake_app_clock.dart';
import '../../helpers/pump_app.dart';

void main() {
  int currentYear() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container.read(currentYearProvider);
  }

  test("appClockProvider GetIt'teki saati verir", () async {
    final clock = FakeAppClock();
    await setUpTestDependencies(clock: clock);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(appClockProvider), same(clock));
  });

  test('currentYear sabit saatin yılını verir', () async {
    await setUpTestDependencies();

    expect(currentYear(), 2026);
  });

  test(
    'currentYear Türkiye saatine göre: 31 Aralık 21:00 UTC yeni yıldır',
    () async {
      await setUpTestDependencies(
        clock: FakeAppClock(DateTime.utc(2026, 12, 31, 20, 59)),
      );
      expect(currentYear(), 2026);

      await setUpTestDependencies(
        clock: FakeAppClock(DateTime.utc(2026, 12, 31, 21)),
      );
      expect(currentYear(), 2027);
    },
  );
}
