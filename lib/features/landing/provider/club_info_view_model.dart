import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/landing/provider/club_info_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'club_info_view_model.g.dart';

/// Kulüp bilgisini okuyan view model. Hero istatistik kartı ve Takıma Katıl
/// formu aynı sağlayıcıyı izler; veri bir kez okunur.
@riverpod
final class ClubInfoViewModel extends _$ClubInfoViewModel
    with ProjectDependencyMixin {
  @override
  ClubInfoState build() => const ClubInfoState();

  /// Kulüp bilgisini okur. Okuma sürüyorsa ya da veri zaten varsa yeniden
  /// okumaz (tek okuma).
  Future<void> fetch() async {
    if (state.isFetching || state.info != null) return;
    state = state.copyWith(isFetching: true, isError: false);
    final result = await clubInfoRepository.fetchClubInfo();
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        info: data,
        isFetching: false,
      ),
      FirebaseFailure() => state.copyWith(isFetching: false, isError: true),
    };
  }

  /// Hatadan sonra okumayı yeniden dener.
  Future<void> retry() => fetch();
}
