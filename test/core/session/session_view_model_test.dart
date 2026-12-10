import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/core/session/session_state.dart';
import 'package:gu_teknofest/core/session/session_view_model.dart';
import 'package:tf_data/tf_data.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository authRepository;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    authRepository = FakeAuthRepository(emitInitial: false);
    GetIt.I.registerSingleton<AuthRepository>(authRepository);
    container = ProviderContainer();
    addTearDown(() async {
      container.dispose();
      await authRepository.dispose();
      await ProjectDependency.reset();
    });
  });

  test('başlangıçta unknown durumundadır', () {
    final state = container.read(sessionViewModelProvider);

    expect(state, const SessionState(status: AuthStatus.unknown));
    expect(state.isSignedIn, isFalse);
    expect(state.isAdminSignedIn, isFalse);
    expect(state.uid, isNull);
    expect(state.email, isNull);
  });

  test('akıştan null gelince signedOut olur', () async {
    container.listen(sessionViewModelProvider, (_, _) {});

    authRepository.emit(null);
    await Future<void>.delayed(Duration.zero);

    final state = container.read(sessionViewModelProvider);
    expect(state, const SessionState());
    expect(state.isSignedIn, isFalse);
    expect(state.isAdminSignedIn, isFalse);
  });

  test('akıştan oturum gelince signedIn ve alanlar güncellenir', () async {
    container.listen(sessionViewModelProvider, (_, _) {});

    authRepository.emit(
      const AdminSession(
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    final state = container.read(sessionViewModelProvider);
    expect(
      state,
      const SessionState(
        status: AuthStatus.signedIn,
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
    expect(state.isSignedIn, isTrue);
    expect(state.isAdminSignedIn, isTrue);
  });

  test('yönetici olmayan oturumda isAdminSignedIn false olur', () async {
    container.listen(sessionViewModelProvider, (_, _) {});

    authRepository.emit(
      const AdminSession(
        uid: 'member-1',
        email: 'uye@ornek.test',
        isAdmin: false,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    final state = container.read(sessionViewModelProvider);
    expect(state.isSignedIn, isTrue);
    expect(state.isAdmin, isFalse);
    expect(state.isAdminSignedIn, isFalse);
  });

  test('signOut repository.signOut çağırır ve akışla signedOut olur', () async {
    container.listen(sessionViewModelProvider, (_, _) {});
    authRepository.emit(
      const AdminSession(
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    await container.read(sessionViewModelProvider.notifier).signOut();
    await Future<void>.delayed(Duration.zero);

    expect(authRepository.signOutCount, 1);
    expect(container.read(sessionViewModelProvider), const SessionState());
  });

  test('signOut hata dönerse durum değişmez', () async {
    container.listen(sessionViewModelProvider, (_, _) {});
    authRepository
      ..signOutResult = const FirebaseFailure(AuthError.network)
      ..emit(
        const AdminSession(
          uid: 'admin-1',
          email: 'yonetici@ornek.test',
          isAdmin: true,
        ),
      );
    await Future<void>.delayed(Duration.zero);

    await container.read(sessionViewModelProvider.notifier).signOut();
    await Future<void>.delayed(Duration.zero);

    expect(authRepository.signOutCount, 1);
    expect(
      container.read(sessionViewModelProvider),
      const SessionState(
        status: AuthStatus.signedIn,
        uid: 'admin-1',
        email: 'yonetici@ornek.test',
        isAdmin: true,
      ),
    );
  });

  test('SessionState.copyWith clearUid ve clearEmail alanları kaldırır', () {
    const state = SessionState(
      status: AuthStatus.signedIn,
      uid: 'a',
      email: 'a@ornek.test',
      isAdmin: true,
    );

    expect(state.copyWith(clearUid: true).uid, isNull);
    expect(state.copyWith(clearEmail: true).email, isNull);
    expect(state.copyWith(status: AuthStatus.signedOut).uid, 'a');
    expect(state.copyWith(status: AuthStatus.signedOut).email, 'a@ornek.test');
    expect(state.copyWith(isAdmin: false).isAdmin, isFalse);
  });
}
