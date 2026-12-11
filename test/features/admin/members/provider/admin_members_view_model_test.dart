import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../../../fakes/fake_member_repository.dart';

final _live = [
  const MemberModel(id: 'm1', name: 'Aktif'),
  const MemberModel(id: 'm2', name: 'Pasif', isActive: false),
];
final _deleted = [
  const MemberModel(id: 'm3', name: 'Silinmiş', isDeleted: true),
];

void main() {
  late FakeMemberRepository fake;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    fake = FakeMemberRepository(FirebaseSuccess(_live))
      ..deletedResult = FirebaseSuccess(_deleted);
    GetIt.I.registerSingleton<MemberRepository>(fake);
    container = ProviderContainer()
      ..listen(adminMembersViewModelProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await ProjectDependency.reset();
    });
  });

  test('canlı liste pasifleri dahil ister', () async {
    final notifier = container.read(adminMembersViewModelProvider.notifier);
    await notifier.fetch();
    expect(fake.includeInactiveCalls, [true]);
    expect(container.read(adminMembersViewModelProvider).members, _live);
  });

  test('silinen görünümü ve soft delete / restore işlemleri', () async {
    final notifier = container.read(adminMembersViewModelProvider.notifier);
    await notifier.fetch();
    expect(await notifier.softDelete('m1'), isTrue);
    expect(container.read(adminMembersViewModelProvider).members, [_live[1]]);
    await notifier.setShowDeleted(true);
    expect(container.read(adminMembersViewModelProvider).members, _deleted);
    expect(await notifier.restore('m3'), isTrue);
    expect(fake.softDeletedIds, ['m1']);
    expect(fake.restoredIds, ['m3']);
  });

  test('okuma sürerken ikinci fetch tek çağrı olur', () async {
    final pending = Completer<FirestoreResult<List<MemberModel>>>();
    fake.pending = pending;
    final notifier = container.read(adminMembersViewModelProvider.notifier);
    final first = notifier.fetch();
    final second = notifier.fetch();
    expect(fake.fetchCount, 1);
    pending.complete(FirebaseSuccess(_live));
    await Future.wait([first, second]);
  });
}
