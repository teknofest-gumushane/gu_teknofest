import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_events_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_events_view_model.g.dart';

@riverpod
final class AdminEventsViewModel extends _$AdminEventsViewModel
    with ProjectDependencyMixin {
  int _requestId = 0;

  @override
  AdminEventsState build() => const AdminEventsState();

  Future<void> fetch() async {
    if (state.isFetching) return;
    await _load(showDeleted: state.showDeleted);
  }

  Future<void> setShowDeleted(bool value) async {
    if (value == state.showDeleted) return;
    state = state.copyWith(
      showDeleted: value,
      events: const [],
      isError: false,
      hasFetched: false,
    );
    await _load(showDeleted: value);
  }

  Future<void> _load({required bool showDeleted}) async {
    final requestId = ++_requestId;
    state = state.copyWith(isFetching: true, isError: false);
    final result = showDeleted
        ? await eventRepository.fetchDeletedEvents()
        : await eventRepository.fetchEvents();
    if (!ref.mounted || requestId != _requestId) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        events: List.unmodifiable(data),
        isFetching: false,
        isError: false,
        hasFetched: true,
        referenceTime: appClock.nowUtc(),
      ),
      FirebaseFailure() => state.copyWith(
        isFetching: false,
        isError: true,
        hasFetched: true,
      ),
    };
  }

  Future<bool> softDelete(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));
    final result = await eventRepository.softDeleteEvent(id);
    if (!ref.mounted) return false;
    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          events: state.showDeleted
              ? state.events
              : List.unmodifiable(
                  state.events.where((event) => event.id != id),
                ),
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure() => () {
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }

  Future<bool> restore(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));
    final result = await eventRepository.restoreEvent(id);
    if (!ref.mounted) return false;
    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          events: state.showDeleted
              ? List.unmodifiable(state.events.where((event) => event.id != id))
              : state.events,
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure() => () {
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }
}
