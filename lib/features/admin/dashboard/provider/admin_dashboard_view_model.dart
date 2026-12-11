import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:gu_teknofest/features/admin/dashboard/provider/admin_dashboard_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_dashboard_view_model.g.dart';

/// Admin panosu (`/admin`) özet verilerini beş repository'den birlikte okur.
@riverpod
final class AdminDashboardViewModel extends _$AdminDashboardViewModel
    with ProjectDependencyMixin {
  @override
  AdminDashboardState build() => const AdminDashboardState();

  /// Tüm özet sayıları ve başvuru durumunu eşzamanlı okur.
  ///
  /// Okuma sürerken tekrar çağrılırsa hiçbir şey yapmaz. Beş çağrıdan herhangi
  /// biri başarısız olursa `isError: true` olur.
  Future<void> fetch() async {
    if (state.isFetching) return;
    state = state.copyWith(isFetching: true, isError: false);

    final eventsFuture = eventRepository.fetchEvents();
    final membersFuture = memberRepository.fetchMembers(includeInactive: true);
    final projectsFuture = projectRepository.fetchProjects();
    final applicationsFuture = joinApplicationRepository.fetchApplications();
    final clubInfoFuture = clubInfoRepository.fetchClubInfo();

    await Future.wait<Object?>([
      eventsFuture,
      membersFuture,
      projectsFuture,
      applicationsFuture,
      clubInfoFuture,
    ]);
    if (!ref.mounted) return;

    final eventsResult = await eventsFuture;
    final membersResult = await membersFuture;
    final projectsResult = await projectsFuture;
    final applicationsResult = await applicationsFuture;
    final clubInfoResult = await clubInfoFuture;

    final failedError = _firstFailure([
      eventsResult,
      membersResult,
      projectsResult,
      applicationsResult,
      clubInfoResult,
    ]);
    if (failedError != null) {
      AppLogger.warn('Pano verileri okunamadı: ${failedError.name}');
      state = state.copyWith(isFetching: false, isError: true);
      return;
    }

    final events = eventsResult.dataOrNull!;
    final members = membersResult.dataOrNull!;
    final projects = projectsResult.dataOrNull!;
    final applications = applicationsResult.dataOrNull!;
    final clubInfo = clubInfoResult.dataOrNull!;

    final now = appClock.nowUtc();
    final upcomingCount = events.where((e) => e.isUpcomingAt(now)).length;
    final activeMembers = members.where((m) => m.isActive).length;

    state = state.copyWith(
      upcomingEventCount: upcomingCount,
      pastEventCount: events.length - upcomingCount,
      memberCount: members.length,
      activeMemberCount: activeMembers,
      projectCount: projects.length,
      applicationCount: applications.length,
      isApplicationOpen: clubInfo.isApplicationOpen,
      isFetching: false,
      isError: false,
      hasFetched: true,
    );
  }

  static FirestoreError? _firstFailure(
    List<FirestoreResult<Object?>> results,
  ) {
    for (final result in results) {
      if (result case FirebaseFailure(:final error)) {
        return error;
      }
    }
    return null;
  }
}
