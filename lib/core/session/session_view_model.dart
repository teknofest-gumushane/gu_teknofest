import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'session_view_model.g.dart';

/// Oturumun tek sahibi: durumu [AuthRepository.watchSession] akışından okur.
@Riverpod(keepAlive: true)
final class SessionViewModel extends _$SessionViewModel
    with ProjectDependencyMixin {
  @override
  SessionState build() {
    final subscription = authRepository.watchSession().listen(_onSession);
    ref.onDispose(subscription.cancel);
    return const SessionState(status: AuthStatus.unknown);
  }

  /// Oturumu kapatır. Durum akıştan yeni değer gelene kadar değişmez.
  Future<void> signOut() async {
    final result = await authRepository.signOut();
    if (result case FirebaseFailure(:final error)) {
      AppLogger.warn('Oturum kapatılamadı: ${error.name}');
    }
  }

  void _onSession(AdminSession? session) {
    if (!ref.mounted) return;
    if (session == null) {
      state = const SessionState();
      return;
    }
    state = SessionState(
      status: AuthStatus.signedIn,
      uid: session.uid,
      email: session.email,
      isAdmin: session.isAdmin,
    );
  }
}
