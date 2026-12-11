import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

final class AdminEventsState extends Equatable {
  const AdminEventsState({
    this.events = const [],
    this.showDeleted = false,
    this.isFetching = false,
    this.isError = false,
    this.hasFetched = false,
    this.busyIds = const {},
    this.referenceTime,
  });

  final List<EventModel> events;
  final bool showDeleted;
  final bool isFetching;
  final bool isError;
  final bool hasFetched;
  final Set<String> busyIds;
  final DateTime? referenceTime;

  AdminEventsState copyWith({
    List<EventModel>? events,
    bool? showDeleted,
    bool? isFetching,
    bool? isError,
    bool? hasFetched,
    Set<String>? busyIds,
    DateTime? referenceTime,
  }) => AdminEventsState(
    events: events ?? this.events,
    showDeleted: showDeleted ?? this.showDeleted,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    hasFetched: hasFetched ?? this.hasFetched,
    busyIds: busyIds ?? this.busyIds,
    referenceTime: referenceTime ?? this.referenceTime,
  );

  @override
  List<Object?> get props => [
    events,
    showDeleted,
    isFetching,
    isError,
    hasFetched,
    busyIds,
    referenceTime,
  ];
}
