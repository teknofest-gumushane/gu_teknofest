import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/landing/provider/team_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'team_view_model.g.dart';

/// Ekibimiz bölümünün view model'i.
///
/// Aktif üyeleri [MemberRepository.fetchMembers] üzerinden bir kez okur;
/// hatadan sonra tekrar çağrıldığında yeniden dener.
@riverpod
final class TeamViewModel extends _$TeamViewModel with ProjectDependencyMixin {
  bool _hasLoaded = false;

  @override
  TeamState build() => const TeamState();

  /// Aktif ekip üyelerini okur. Okuma sürüyorsa ya da veri zaten başarıyla
  /// okunduysa yeniden istek atmaz.
  Future<void> fetch() async {
    if (state.isFetching || _hasLoaded) return;
    state = state.copyWith(isFetching: true, isError: false);
    final result = await memberRepository.fetchMembers();
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => _onSuccess(data),
      FirebaseFailure() => state.copyWith(isFetching: false, isError: true),
    };
  }

  TeamState _onSuccess(List<MemberModel> data) {
    _hasLoaded = true;
    return state.copyWith(
      members: List.unmodifiable(data),
      isFetching: false,
    );
  }
}
