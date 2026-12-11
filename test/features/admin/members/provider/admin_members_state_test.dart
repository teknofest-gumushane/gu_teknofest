import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  const member = MemberModel(id: 'm1', name: 'Üye');

  test('varsayılan değerler boştur', () {
    const state = AdminMembersState();
    expect(state.members, isEmpty);
    expect(state.showDeleted, isFalse);
    expect(state.isFetching, isFalse);
    expect(state.isError, isFalse);
    expect(state.hasFetched, isFalse);
    expect(state.busyIds, isEmpty);
  });

  test('varsayılan durum ve copyWith tüm alanları taşır', () {
    final state = const AdminMembersState().copyWith(
      members: const [member],
      showDeleted: true,
      isFetching: true,
      isError: true,
      hasFetched: true,
      busyIds: const {'m1'},
    );
    expect(state.members, const [member]);
    expect(state.showDeleted, isTrue);
    expect(state.isFetching, isTrue);
    expect(state.isError, isTrue);
    expect(state.hasFetched, isTrue);
    expect(state.busyIds, const {'m1'});
    expect(state.copyWith(), state);
  });

  test('eşitlik altı alanın tamamını karşılaştırır', () {
    const a = AdminMembersState(
      members: [member],
      showDeleted: true,
      isFetching: true,
      isError: true,
      hasFetched: true,
      busyIds: {'m1'},
    );
    const b = AdminMembersState(
      members: [member],
      showDeleted: true,
      isFetching: true,
      isError: true,
      hasFetched: true,
      busyIds: {'m1'},
    );

    expect(a, equals(b));
    expect(a, isNot(equals(a.copyWith(members: const []))));
    expect(a, isNot(equals(a.copyWith(showDeleted: false))));
    expect(a, isNot(equals(a.copyWith(isFetching: false))));
    expect(a, isNot(equals(a.copyWith(isError: false))));
    expect(a, isNot(equals(a.copyWith(hasFetched: false))));
    expect(a, isNot(equals(a.copyWith(busyIds: const {}))));
  });
}
