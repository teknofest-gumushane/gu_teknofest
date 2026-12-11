import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

final class AdminMembersState extends Equatable {
  const AdminMembersState({
    this.members = const [],
    this.showDeleted = false,
    this.isFetching = false,
    this.isError = false,
    this.hasFetched = false,
    this.busyIds = const {},
  });

  final List<MemberModel> members;
  final bool showDeleted;
  final bool isFetching;
  final bool isError;
  final bool hasFetched;
  final Set<String> busyIds;

  AdminMembersState copyWith({
    List<MemberModel>? members,
    bool? showDeleted,
    bool? isFetching,
    bool? isError,
    bool? hasFetched,
    Set<String>? busyIds,
  }) => AdminMembersState(
    members: members ?? this.members,
    showDeleted: showDeleted ?? this.showDeleted,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    hasFetched: hasFetched ?? this.hasFetched,
    busyIds: busyIds ?? this.busyIds,
  );

  @override
  List<Object?> get props => [
    members,
    showDeleted,
    isFetching,
    isError,
    hasFetched,
    busyIds,
  ];
}
