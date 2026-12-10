import 'dart:async';

import 'package:tf_data/tf_data.dart';

/// Testler için elle yazılmış [AuthRepository] sahtesi.
///
/// Oturum akışını [emit] ile dışarıdan yönetir; `signIn` ve `signOut`
/// çağrılarını sayar, isteğe bağlı bekleyen [Completer] destekler.
final class FakeAuthRepository implements AuthRepository {
  /// [emitInitial] `true` ise `watchSession()` dinlendiğinde [initialSession]
  /// değerini hemen yayınlar; `false` ise dinleyici ilk [emit] çağrısına kadar
  /// bekler (oturum `unknown` testi için).
  FakeAuthRepository({
    AdminSession? initialSession,
    this.emitInitial = true,
  }) : _current = initialSession;

  final StreamController<AdminSession?> _controller =
      StreamController<AdminSession?>.broadcast();

  /// Dinleyici bağlandığında başlangıç oturumunu hemen yayınlar mı.
  final bool emitInitial;
  AdminSession? _current;

  /// `signIn` için dönülecek varsayılan sonuç.
  AuthResult<AdminSession> signInResult = const FirebaseFailure(
    AuthError.invalidCredentials,
  );

  /// Doluysa `signIn` bu `Completer` tamamlanana kadar bekler.
  Completer<AuthResult<AdminSession>>? pendingSignIn;

  /// `signOut` için dönülecek sonuç.
  AuthResult<void> signOutResult = const FirebaseSuccess(null);

  /// `signIn` çağrı sayısı.
  int signInCount = 0;

  /// `signOut` çağrı sayısı.
  int signOutCount = 0;

  /// Son `signIn` çağrısındaki e-posta.
  String? lastEmail;

  /// Son `signIn` çağrısındaki şifre.
  String? lastPassword;

  /// Oturum akışına yeni değer yayınlar.
  void emit(AdminSession? session) {
    _current = session;
    if (!_controller.isClosed) {
      _controller.add(session);
    }
  }

  @override
  Stream<AdminSession?> watchSession() => Stream<AdminSession?>.multi((multi) {
    if (emitInitial) {
      multi.add(_current);
    }
    final subscription = _controller.stream.listen(
      multi.add,
      onError: multi.addError,
      onDone: multi.close,
    );
    multi.onCancel = subscription.cancel;
  });

  @override
  Future<AuthResult<AdminSession>> signIn({
    required String email,
    required String password,
  }) async {
    signInCount++;
    lastEmail = email;
    lastPassword = password;
    final pending = pendingSignIn;
    final result = pending != null ? await pending.future : signInResult;
    if (result case FirebaseSuccess(:final data)) {
      emit(data);
    }
    return result;
  }

  @override
  Future<AuthResult<void>> signOut() async {
    signOutCount++;
    final result = signOutResult;
    if (result is FirebaseSuccess<void, AuthError>) {
      emit(null);
    }
    return result;
  }

  /// Akış denetleyicisini kapatır.
  Future<void> dispose() => _controller.close();
}
