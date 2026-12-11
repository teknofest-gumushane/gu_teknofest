import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  test('varsayılan durum ve copyWith tüm alanları taşır', () {
    const member = MemberModel(id: 'm1', name: 'Üye');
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
  });
}
