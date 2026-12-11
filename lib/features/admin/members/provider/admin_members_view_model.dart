import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/members/provider/admin_members_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_members_view_model.g.dart';

@riverpod
final class AdminMembersViewModel extends _$AdminMembersViewModel
    with ProjectDependencyMixin {
  @override
  AdminMembersState build() => const AdminMembersState();

  Future<void> fetch() async {
    if (state.isFetching) return;
    await _load(showDeleted: state.showDeleted);
  }

  Future<void> setShowDeleted(bool value) async {
    if (value == state.showDeleted) return;
    state = state.copyWith(
      showDeleted: value,
      members: const [],
      isError: false,
      hasFetched: false,
    );
    await _load(showDeleted: value);
  }

  Future<void> _load({required bool showDeleted}) async {
    state = state.copyWith(isFetching: true, isError: false);
    final result = showDeleted
        ? await memberRepository.fetchDeletedMembers()
        : await memberRepository.fetchMembers(includeInactive: true);
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        members: List.unmodifiable(data),
        isFetching: false,
        isError: false,
        hasFetched: true,
      ),
      FirebaseFailure() => state.copyWith(
        isFetching: false,
        isError: true,
        hasFetched: true,
      ),
    };
  }

  Future<bool> softDelete(String id) => _mutate(
    id,
    memberRepository.softDeleteMember,
    removeFromList: !state.showDeleted,
  );

  Future<bool> restore(String id) => _mutate(
    id,
    memberRepository.restoreMember,
    removeFromList: state.showDeleted,
  );

  Future<bool> _mutate(
    String id,
    Future<FirestoreResult<void>> Function(String) action, {
    required bool removeFromList,
  }) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));
    final result = await action(id);
    if (!ref.mounted) return false;
    final busy = Set<String>.of(state.busyIds)..remove(id);
    if (result is FirebaseSuccess<void, FirestoreError>) {
      state = state.copyWith(
        members: removeFromList
            ? List.unmodifiable(state.members.where((item) => item.id != id))
            : state.members,
        busyIds: Set.unmodifiable(busy),
      );
      return true;
    }
    state = state.copyWith(busyIds: Set.unmodifiable(busy));
    return false;
  }
}
