import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/dashboard/provider/admin_dashboard_state.dart';

void main() {
  test('varsayılan değerler ve Equatable eşitliği', () {
    const a = AdminDashboardState();
    const b = AdminDashboardState();

    expect(a, equals(b));
    expect(a.upcomingEventCount, 0);
    expect(a.pastEventCount, 0);
    expect(a.memberCount, 0);
    expect(a.activeMemberCount, 0);
    expect(a.projectCount, 0);
    expect(a.applicationCount, 0);
    expect(a.isApplicationOpen, isNull);
    expect(a.isFetching, isFalse);
    expect(a.isError, isFalse);
    expect(a.hasFetched, isFalse);
  });

  test('copyWith tüm alanları günceller ve clearApplicationOpen sıfırlar', () {
    const initial = AdminDashboardState();
    final updated = initial.copyWith(
      upcomingEventCount: 2,
      pastEventCount: 5,
      memberCount: 12,
      activeMemberCount: 10,
      projectCount: 4,
      applicationCount: 7,
      isApplicationOpen: true,
      isFetching: true,
      isError: true,
      hasFetched: true,
    );

    expect(updated, isNot(equals(initial)));
    expect(updated.upcomingEventCount, 2);
    expect(updated.pastEventCount, 5);
    expect(updated.memberCount, 12);
    expect(updated.activeMemberCount, 10);
    expect(updated.projectCount, 4);
    expect(updated.applicationCount, 7);
    expect(updated.isApplicationOpen, isTrue);
    expect(updated.isFetching, isTrue);
    expect(updated.isError, isTrue);
    expect(updated.hasFetched, isTrue);

    final cleared = updated.copyWith(clearApplicationOpen: true);
    expect(cleared.isApplicationOpen, isNull);
    expect(cleared.projectCount, 4);
  });
}
