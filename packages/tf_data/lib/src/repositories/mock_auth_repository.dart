import 'dart:async';

import 'package:tf_data/src/core/auth_error.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/models/admin_session.dart';
import 'package:tf_data/src/repositories/auth_repository.dart';
import 'package:tf_data/src/repositories/mock_data_source.dart';

/// Sahte kimlik doğrulama repository'si (`ENV=mock`).
///
/// Hesapları `assets/mock/admin_accounts.json` dosyasından okur. E-posta
/// kırpılıp küçültülerek eşlenir, şifre birebir karşılaştırılır.
final class MockAuthRepository implements AuthRepository {
  /// Verilen [MockDataSource] üzerinden okuyan sahte repository oluşturur.
  ///
  /// [asset] `null` ise hesap yoktur (her giriş
  /// [AuthError.invalidCredentials]).
  MockAuthRepository(this._source, {this.asset = defaultAsset});

  /// Varsayılan sahte hesap dosyası adı.
  static const String defaultAsset = 'admin_accounts';

  final MockDataSource _source;

  /// Okunacak sahte hesap dosyasının adı; `null` ise hesap yoktur.
  final String? asset;
  final StreamController<AdminSession?> _controller =
      StreamController<AdminSession?>.broadcast();

  AdminSession? _current;

  @override
  Stream<AdminSession?> watchSession() => Stream<AdminSession?>.multi((multi) {
    multi.add(_current);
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
    final assetName = asset;
    if (assetName == null) {
      return const FirebaseFailure(AuthError.invalidCredentials);
    }

    final List<Map<String, Object?>> records;
    try {
      records = await _source.readList(assetName);
    } on Object {
      return const FirebaseFailure(AuthError.unknown);
    }

    final normalizedEmail = email.trim().toLowerCase();
    for (final raw in records) {
      final uid = raw['uid'];
      final accountEmail = raw['email'];
      final accountPassword = raw['password'];
      final isAdmin = raw['isAdmin'];
      if (uid is! String ||
          accountEmail is! String ||
          accountPassword is! String ||
          isAdmin is! bool) {
        return const FirebaseFailure(AuthError.unknown);
      }

      if (accountEmail.trim().toLowerCase() == normalizedEmail &&
          accountPassword == password) {
        final session = AdminSession(
          uid: uid,
          email: accountEmail,
          isAdmin: isAdmin,
        );
        _current = session;
        _controller.add(session);
        return FirebaseSuccess(session);
      }
    }

    return const FirebaseFailure(AuthError.invalidCredentials);
  }

  @override
  Future<AuthResult<void>> signOut() async {
    _current = null;
    _controller.add(null);
    return const FirebaseSuccess(null);
  }
}
