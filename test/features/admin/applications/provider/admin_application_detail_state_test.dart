import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_application_detail_state.dart';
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
    const a = AdminApplicationDetailState();
    const b = AdminApplicationDetailState();

    expect(a, equals(b));
    expect(a.application, isNull);
    expect(a.isDeleted, isFalse);
    expect(a.isLoading, isFalse);
    expect(a.isLoadError, isFalse);
    expect(a.isNotFound, isFalse);
  });

  test('copyWith beş alanı günceller ve clearApplication temizler', () {
    const initial = AdminApplicationDetailState();
    final updated = initial.copyWith(
      application: _sample,
      isDeleted: true,
      isLoading: true,
      isLoadError: true,
      isNotFound: true,
    );

    expect(updated, isNot(equals(initial)));
    expect(updated.application, _sample);
    expect(updated.isDeleted, isTrue);
    expect(updated.isLoading, isTrue);
    expect(updated.isLoadError, isTrue);
    expect(updated.isNotFound, isTrue);

    final cleared = updated.copyWith(clearApplication: true);
    expect(cleared.application, isNull);
    expect(cleared.isDeleted, isTrue);
  });
}
