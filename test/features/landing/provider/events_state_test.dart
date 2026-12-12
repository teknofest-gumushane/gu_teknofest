import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/provider/events_state.dart';
import 'package:tf_data/tf_data.dart';

void main() {
  final upcomingEvent = EventModel(
    id: 'e1',
    name: 'Örnek Yaklaşan',
    eventTime: DateTime.utc(2027, 2, 18, 13),
  );
  final pastEvent = EventModel(
    id: 'e2',
    name: 'Örnek Geçmiş',
    eventTime: DateTime.utc(2026, 10, 22, 11),
  );

  group('EventsState', () {
    test('varsayılan değerlerle oluşur ve isEmpty true döner', () {
      const state = EventsState();

      expect(state.upcoming, isEmpty);
      expect(state.past, isEmpty);
      expect(state.isFetching, isFalse);
      expect(state.isError, isFalse);
      expect(state.hasFetched, isFalse);
      expect(state.isPastExpanded, isFalse);
      expect(state.isEmpty, isTrue);
      expect(state.hasHiddenPast, isFalse);
      expect(state.visiblePast, isEmpty);
    });

    test('visiblePast ilk pastPreviewCount kaydı verir, açılınca tamamını', () {
      final many = [
        for (var i = 0; i < EventsState.pastPreviewCount + 1; i++)
          pastEvent.copyWith(id: 'p$i'),
      ];
      final exact = many.take(EventsState.pastPreviewCount).toList();

      expect(EventsState(past: exact).hasHiddenPast, isFalse);
      expect(EventsState(past: exact).visiblePast, exact);

      final collapsed = EventsState(past: many);
      expect(collapsed.hasHiddenPast, isTrue);
      expect(collapsed.visiblePast, exact);

      final expanded = collapsed.copyWith(isPastExpanded: true);
      expect(expanded.hasHiddenPast, isFalse);
      expect(expanded.visiblePast, many);
    });

    test('isEmpty her iki liste de boşken true, biri doluyken false döner', () {
      expect(const EventsState().isEmpty, isTrue);
      expect(EventsState(upcoming: [upcomingEvent]).isEmpty, isFalse);
      expect(EventsState(past: [pastEvent]).isEmpty, isFalse);
      expect(
        EventsState(upcoming: [upcomingEvent], past: [pastEvent]).isEmpty,
        isFalse,
      );
    });

    test('copyWith her seferinde yalnızca verilen alanı değiştirir', () {
      final base = EventsState(
        upcoming: [upcomingEvent],
        past: [pastEvent],
        isFetching: true,
        isError: true,
        hasFetched: true,
        isPastExpanded: true,
      );

      final withUpcoming = base.copyWith(upcoming: const []);
      expect(withUpcoming.upcoming, isEmpty);
      expect(withUpcoming.past, [pastEvent]);
      expect(withUpcoming.isFetching, isTrue);
      expect(withUpcoming.isError, isTrue);
      expect(withUpcoming.hasFetched, isTrue);

      final withPast = base.copyWith(past: const []);
      expect(withPast.upcoming, [upcomingEvent]);
      expect(withPast.past, isEmpty);
      expect(withPast.isFetching, isTrue);
      expect(withPast.isError, isTrue);
      expect(withPast.hasFetched, isTrue);

      final withFetching = base.copyWith(isFetching: false);
      expect(withFetching.upcoming, [upcomingEvent]);
      expect(withFetching.past, [pastEvent]);
      expect(withFetching.isFetching, isFalse);
      expect(withFetching.isError, isTrue);
      expect(withFetching.hasFetched, isTrue);

      final withError = base.copyWith(isError: false);
      expect(withError.upcoming, [upcomingEvent]);
      expect(withError.past, [pastEvent]);
      expect(withError.isFetching, isTrue);
      expect(withError.isError, isFalse);
      expect(withError.hasFetched, isTrue);

      final withHasFetched = base.copyWith(hasFetched: false);
      expect(withHasFetched.upcoming, [upcomingEvent]);
      expect(withHasFetched.past, [pastEvent]);
      expect(withHasFetched.isFetching, isTrue);
      expect(withHasFetched.isError, isTrue);
      expect(withHasFetched.hasFetched, isFalse);
      expect(withHasFetched.isPastExpanded, isTrue);

      final withExpanded = base.copyWith(isPastExpanded: false);
      expect(withExpanded.upcoming, [upcomingEvent]);
      expect(withExpanded.past, [pastEvent]);
      expect(withExpanded.isFetching, isTrue);
      expect(withExpanded.isError, isTrue);
      expect(withExpanded.hasFetched, isTrue);
      expect(withExpanded.isPastExpanded, isFalse);

      expect(base.copyWith(), base);
    });

    test('props altı alanın tamamını içerir', () {
      final a = EventsState(
        upcoming: [upcomingEvent],
        past: [pastEvent],
        isFetching: true,
      );
      final same = EventsState(
        upcoming: [upcomingEvent],
        past: [pastEvent],
        isFetching: true,
      );

      expect(a, same);
      expect(a, isNot(EventsState(past: [pastEvent], isFetching: true)));
      expect(
        a,
        isNot(EventsState(upcoming: [upcomingEvent], isFetching: true)),
      );
      expect(
        a,
        isNot(EventsState(upcoming: [upcomingEvent], past: [pastEvent])),
      );
      expect(
        a,
        isNot(
          EventsState(
            upcoming: [upcomingEvent],
            past: [pastEvent],
            isFetching: true,
            isError: true,
          ),
        ),
      );
      expect(
        a,
        isNot(
          EventsState(
            upcoming: [upcomingEvent],
            past: [pastEvent],
            isFetching: true,
            hasFetched: true,
          ),
        ),
      );
      expect(
        a,
        isNot(
          EventsState(
            upcoming: [upcomingEvent],
            past: [pastEvent],
            isFetching: true,
            isPastExpanded: true,
          ),
        ),
      );
    });
  });
}
