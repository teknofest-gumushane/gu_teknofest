import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/core/di/project_dependency.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_state.dart';
import 'package:gu_teknofest/features/auth/provider/admin_login_view_model.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

import '../../../fakes/fake_auth_repository.dart';

final class _SteppableClock implements AppClock {
  _SteppableClock(DateTime initial) : _now = initial.toUtc();

  static const AppClock _system = SystemAppClock();
  DateTime _now;

  void advance(Duration delta) => _now = _now.add(delta);

  @override
  DateTime nowUtc() => _now;

  @override
  String istanbulDayKey(DateTime utc) => _system.istanbulDayKey(utc);

  @override
  String istanbulDay(DateTime utc) => _system.istanbulDay(utc);

  @override
  DateTime istanbulStartOfDay(DateTime utc) => _system.istanbulStartOfDay(utc);
}

void main() {
  late FakeAuthRepository authRepository;
  late _SteppableClock clock;
  late LoginThrottle throttle;
  late ProviderContainer container;

  setUp(() async {
    await ProjectDependency.reset();
    authRepository = FakeAuthRepository();
    clock = _SteppableClock(DateTime.utc(2026, 12, 10, 12));
    throttle = LoginThrottle(clock);
    GetIt.I
      ..registerSingleton<AuthRepository>(authRepository)
      ..registerSingleton<LoginThrottle>(throttle);
    container = ProviderContainer();
    addTearDown(() async {
      container.dispose();
      await authRepository.dispose();
      await ProjectDependency.reset();
    });
  });

  test(
    'boş form iki alanı required ile işaretler ve repository çağrılmaz',
    () async {
      await container
          .read(adminLoginViewModelProvider.notifier)
          .signIn(email: '   ', password: '');

      final state = container.read(adminLoginViewModelProvider);
      expect(state.errors, {
        AdminLoginField.email: FormFieldError.required,
        AdminLoginField.password: FormFieldError.required,
      });
      expect(authRepository.signInCount, 0);
    },
  );

  test('geçersiz e-posta invalidEmail verir ve repository çağrılmaz', () async {
    await container
        .read(adminLoginViewModelProvider.notifier)
        .signIn(email: 'gecersiz-posta', password: 'sifre');

    final state = container.read(adminLoginViewModelProvider);
    expect(state.errors, {AdminLoginField.email: FormFieldError.invalidEmail});
    expect(authRepository.signInCount, 0);
  });

  test(
    'beş hatalı denemeden sonra altıncı deneme kilitlenir; 30 sn sonra açılır',
    () async {
      final notifier = container.read(adminLoginViewModelProvider.notifier);

      for (var i = 0; i < Limits.loginMaxFailedAttempts; i++) {
        await notifier.signIn(email: 'yonetici@ornek.test', password: 'yanlis');
        final state = container.read(adminLoginViewModelProvider);
        expect(state.error, AdminLoginError.invalidCredentials);
        expect(state.isSubmitting, isFalse);
      }
      expect(authRepository.signInCount, Limits.loginMaxFailedAttempts);

      // Altıncı deneme repository'yi çağırmadan kilitlenir.
      await notifier.signIn(email: 'yonetici@ornek.test', password: 'yanlis');
      final lockedState = container.read(adminLoginViewModelProvider);
      expect(authRepository.signInCount, Limits.loginMaxFailedAttempts);
      expect(lockedState.error, AdminLoginError.lockedOut);
      expect(lockedState.lockedFor, isNotNull);
      expect(lockedState.lockedFor!.inSeconds, greaterThan(0));

      // 30 sn ilerleyince yeniden denenebilir.
      clock.advance(Limits.loginLockout);
      authRepository.signInResult = const FirebaseSuccess(
        AdminSession(
          uid: 'a1',
          email: 'yonetici@ornek.test',
          isAdmin: true,
        ),
      );
      await notifier.signIn(email: 'yonetici@ornek.test', password: 'dogru');

      final successState = container.read(adminLoginViewModelProvider);
      expect(authRepository.signInCount, Limits.loginMaxFailedAttempts + 1);
      expect(successState.error, isNull);
      expect(successState.lockedFor, isNull);
      expect(successState.isSubmitting, isFalse);
    },
  );

  test('yönetici olmayan hesap notAdmin verir ve signOut çağrılır', () async {
    authRepository.signInResult = const FirebaseSuccess(
      AdminSession(uid: 'm1', email: 'uye@ornek.test', isAdmin: false),
    );

    await container
        .read(adminLoginViewModelProvider.notifier)
        .signIn(email: 'uye@ornek.test', password: 'dogru');

    final state = container.read(adminLoginViewModelProvider);
    expect(state.error, AdminLoginError.notAdmin);
    expect(state.isSubmitting, isFalse);
    expect(authRepository.signOutCount, 1);
    expect(throttle.check('uye@ornek.test'), isNull);
  });

  group('AuthError eşlemesi', () {
    const cases = <(AuthError, AdminLoginError)>[
      (AuthError.userDisabled, AdminLoginError.userDisabled),
      (AuthError.tooManyRequests, AdminLoginError.tooManyRequests),
      (AuthError.network, AdminLoginError.network),
      (AuthError.sessionExpired, AdminLoginError.unknown),
      (AuthError.unknown, AdminLoginError.unknown),
    ];

    for (final (authError, expected) in cases) {
      test('${authError.name} → ${expected.name}', () async {
        authRepository.signInResult = FirebaseFailure(authError);

        await container
            .read(adminLoginViewModelProvider.notifier)
            .signIn(email: 'yonetici@ornek.test', password: 'sifre');

        final state = container.read(adminLoginViewModelProvider);
        expect(state.error, expected);
        expect(state.isSubmitting, isFalse);
      });
    }
  });

  test('başarılı giriş hatayı temizler ve kilit sayacını sıfırlar', () async {
    final notifier = container.read(adminLoginViewModelProvider.notifier);

    // Dört hata + ardından başarı sayacı sıfırlamalı.
    for (var i = 0; i < Limits.loginMaxFailedAttempts - 1; i++) {
      await notifier.signIn(email: 'yonetici@ornek.test', password: 'yanlis');
    }

    authRepository.signInResult = const FirebaseSuccess(
      AdminSession(uid: 'a1', email: 'yonetici@ornek.test', isAdmin: true),
    );
    await notifier.signIn(email: 'yonetici@ornek.test', password: 'dogru');

    final state = container.read(adminLoginViewModelProvider);
    expect(state.error, isNull);
    expect(state.lockedFor, isNull);
    expect(state.isSubmitting, isFalse);

    // Bir hata daha kilit açmamalı çünkü sayaç sıfırlandı.
    authRepository.signInResult = const FirebaseFailure(
      AuthError.invalidCredentials,
    );
    await notifier.signIn(email: 'yonetici@ornek.test', password: 'yanlis');
    expect(throttle.check('yonetici@ornek.test'), isNull);
  });

  test('gönderim sürerken ikinci signIn çağrısı yok sayılır', () async {
    final pending = Completer<AuthResult<AdminSession>>();
    authRepository.pendingSignIn = pending;

    final notifier = container.read(adminLoginViewModelProvider.notifier);
    final first = notifier.signIn(
      email: 'yonetici@ornek.test',
      password: 'dogru',
    );
    expect(container.read(adminLoginViewModelProvider).isSubmitting, isTrue);

    await notifier.signIn(email: 'yonetici@ornek.test', password: 'dogru');
    expect(authRepository.signInCount, 1);

    pending.complete(
      const FirebaseSuccess(
        AdminSession(uid: 'a1', email: 'yonetici@ornek.test', isAdmin: true),
      ),
    );
    await first;
    expect(container.read(adminLoginViewModelProvider).isSubmitting, isFalse);
  });

  test('clearError yalnızca verilen alanın hatasını temizler', () async {
    final notifier = container.read(adminLoginViewModelProvider.notifier);
    await notifier.signIn(email: '', password: '');

    notifier.clearError(AdminLoginField.email);

    expect(container.read(adminLoginViewModelProvider).errors, {
      AdminLoginField.password: FormFieldError.required,
    });
  });
}
