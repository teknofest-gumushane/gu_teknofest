import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/landing/provider/events_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'events_view_model.g.dart';

/// Etkinlikler bölümünün view model'i.
///
/// Etkinlikleri [EventRepository] üzerinden okur; yaklaşan ve geçmiş ayrımını
/// [AppClock.nowUtc] anına göre yapar (`EventModel.isUpcomingAt`).
@riverpod
final class EventsViewModel extends _$EventsViewModel
    with ProjectDependencyMixin {
  @override
  EventsState build() => const EventsState();

  /// Etkinlikleri okur. Okuma zaten sürüyorsa yeniden başlatmaz.
  Future<void> fetch() async {
    if (state.isFetching) return;
    state = state.copyWith(isFetching: true, isError: false);
    final result = await eventRepository.fetchEvents();
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => _splitEvents(data),
      FirebaseFailure() => state.copyWith(
        isFetching: false,
        isError: true,
        hasFetched: true,
      ),
    };
  }

  /// Geçmiş etkinliklerin tamamını açar ("Tümünü göster").
  void showAllPast() {
    if (state.isPastExpanded) return;
    state = state.copyWith(isPastExpanded: true);
  }

  EventsState _splitEvents(List<EventModel> events) {
    final now = appClock.nowUtc();
    final upcoming = <EventModel>[];
    final past = <EventModel>[];
    for (final event in events) {
      if (event.isUpcomingAt(now)) {
        upcoming.add(event);
      } else {
        past.add(event);
      }
    }
    upcoming.sort((a, b) => a.eventTime.compareTo(b.eventTime));
    past.sort((a, b) => b.eventTime.compareTo(a.eventTime));
    return state.copyWith(
      upcoming: List.unmodifiable(upcoming),
      past: List.unmodifiable(past),
      isFetching: false,
      hasFetched: true,
    );
  }
}
