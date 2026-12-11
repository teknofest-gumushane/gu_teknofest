import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:gu_teknofest/features/admin/applications/provider/admin_application_detail_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_application_detail_view_model.g.dart';

/// Tek başvurunun ayrıntısını yükleyen otomatik kapanan view model.
///
/// Ekrandan çıkınca veri bellekten düşer; günlük kayıtlarına yalnızca hata
/// kodu yazılır, kişisel veri aktarılmaz.
@riverpod
final class AdminApplicationDetailViewModel
    extends _$AdminApplicationDetailViewModel
    with ProjectDependencyMixin {
  int _requestId = 0;

  @override
  AdminApplicationDetailState build() => const AdminApplicationDetailState();

  /// [id] kimlikli başvuruyu önce canlı, orada yoksa silinmiş listeden arar.
  Future<void> load(String id) async {
    final requestId = ++_requestId;
    state = state.copyWith(
      clearApplication: true,
      isDeleted: false,
      isLoading: true,
      isLoadError: false,
      isNotFound: false,
    );

    final activeResult = await joinApplicationRepository.fetchApplications();
    if (!ref.mounted || requestId != _requestId) return;

    switch (activeResult) {
      case FirebaseFailure(:final error):
        AppLogger.warn('Başvuru ayrıntısı yüklenemedi: ${error.name}');
        state = state.copyWith(isLoading: false, isLoadError: true);
        return;
      case FirebaseSuccess(:final data):
        final found = _findById(data, id);
        if (found != null) {
          state = state.copyWith(
            application: found,
            isDeleted: false,
            isLoading: false,
          );
          return;
        }
    }

    final deletedResult = await joinApplicationRepository
        .fetchDeletedApplications();
    if (!ref.mounted || requestId != _requestId) return;

    switch (deletedResult) {
      case FirebaseFailure(:final error):
        AppLogger.warn('Silinmiş başvuru ayrıntısı yüklenemedi: ${error.name}');
        state = state.copyWith(isLoading: false, isLoadError: true);
      case FirebaseSuccess(:final data):
        final found = _findById(data, id);
        if (found != null) {
          state = state.copyWith(
            application: found,
            isDeleted: true,
            isLoading: false,
          );
        } else {
          state = state.copyWith(isLoading: false, isNotFound: true);
        }
    }
  }

  static JoinApplicationModel? _findById(
    List<JoinApplicationModel> items,
    String id,
  ) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
