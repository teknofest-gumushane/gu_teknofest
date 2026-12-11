import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_applications_state.dart';
import 'package:tf_data/tf_data.dart';

const _sample = JoinApplicationModel(
  id: 'app-1',
  firstName: 'Örnek',
  lastName: 'Başvuran',
  classYear: '2. sınıf',
  department: 'Bilgisayar Mühendisliği',
  email: 'ornek@ornek.test',
  phone: '+905550000000',
);

void main() {
  test('varsayılan değerler ve Equatable eşitliği', () {
    const a = AdminApplicationsState();
    const b = AdminApplicationsState();

    expect(a, equals(b));
    expect(a.applications, isEmpty);
    expect(a.showDeleted, isFalse);
    expect(a.isFetching, isFalse);
    expect(a.isError, isFalse);
    expect(a.hasFetched, isFalse);
    expect(a.busyIds, isEmpty);
  });

  test('copyWith altı alanı günceller', () {
    const initial = AdminApplicationsState();
    final updated = initial.copyWith(
      applications: const [_sample],
      showDeleted: true,
      isFetching: true,
      isError: true,
      hasFetched: true,
      busyIds: const {'app-1'},
    );

    expect(updated, isNot(equals(initial)));
    expect(updated.applications, const [_sample]);
    expect(updated.showDeleted, isTrue);
    expect(updated.isFetching, isTrue);
    expect(updated.isError, isTrue);
    expect(updated.hasFetched, isTrue);
    expect(updated.busyIds, const {'app-1'});
  });
}
