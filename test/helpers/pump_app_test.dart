import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../fakes/fake_app_clock.dart';
import 'pump_app.dart';

void main() {
  group('setUpTestDependencies', () {
    testWidgets(
      'repository okuması runAsync olmadan bir pump ile tamamlanır',
      (tester) async {
        await setUpTestDependencies();

        FirestoreResult<List<ProjectModel>>? result;
        unawaited(
          GetIt.I<ProjectRepository>().fetchProjects().then(
            (value) => result = value,
          ),
        );
        await tester.pump();

        expect(
          result,
          isA<FirebaseSuccess<List<ProjectModel>, FirestoreError>>(),
        );
        final projects = switch (result!) {
          FirebaseSuccess(:final data) => data,
          FirebaseFailure() => const <ProjectModel>[],
        };
        // Dosyada dört kayıt var; biri silinmiş (isDeleted: true).
        expect(projects, hasLength(3));
      },
    );

    test('saat verilmezse FakeAppClock kullanılır', () async {
      await setUpTestDependencies();

      expect(GetIt.I<AppClock>().nowUtc(), FakeAppClock.defaultNow);
    });

    test('verilen saat kullanılır', () async {
      final now = DateTime.utc(2027, 3, 1, 12);

      await setUpTestDependencies(clock: FakeAppClock(now));

      expect(GetIt.I<AppClock>().nowUtc(), now);
    });
  });

  group('FakeAppClock', () {
    test('gün hesapları Türkiye saatine göre yapılır', () {
      final clock = FakeAppClock();
      // 21:30 UTC, İstanbul'da ertesi günün 00:30'u.
      final lateEvening = DateTime.utc(2026, 11, 15, 21, 30);

      expect(clock.istanbulDay(lateEvening), '2026-11-16');
      expect(clock.istanbulDayKey(lateEvening), '20261116');
      expect(
        clock.istanbulStartOfDay(lateEvening),
        DateTime.utc(2026, 11, 15, 21),
      );
    });
  });

  group('pumpApp', () {
    testWidgets('settle: false sonsuz animasyonda takılmadan döner', (
      tester,
    ) async {
      await tester.pumpApp(
        const Center(child: CircularProgressIndicator()),
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
