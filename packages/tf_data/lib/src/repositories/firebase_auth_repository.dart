import 'package:tf_data/src/constants/firestore_collections.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/models/admin_session.dart';
import 'package:tf_data/src/repositories/auth_repository.dart';
import 'package:tf_data/src/repositories/repository_helpers.dart';
import 'package:tf_data/src/services/auth_service.dart';
import 'package:tf_data/src/services/firestore_service.dart';

/// [AuthRepository]'nin Firebase uygulaması: oturum [AuthService]'ten,
/// yönetici yetkisi `admins/{uid}` belgesinin varlığından gelir (D-39).
///
/// Hatalı giriş kilidi (`LoginThrottle`) ve yönetici olmayan kullanıcıların
/// çıkarılması bu katmanda yapılmaz; view model ve yönlendirici sorumludur.
final class FirebaseAuthRepository implements AuthRepository {
  /// Verilen [AuthService] ve [FirestoreService] ile repository oluşturur.
  FirebaseAuthRepository(this._auth, this._firestore);

  final AuthService _auth;
  final FirestoreService _firestore;

  @override
  Stream<AdminSession?> watchSession() => _auth.authStateChanges().asyncMap(
    (user) => user == null ? Future<AdminSession?>.value() : _sessionFor(user),
  );

  @override
  Future<AuthResult<AdminSession>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signIn(email: email, password: password);
    return switch (result) {
      FirebaseSuccess(:final data) => FirebaseSuccess(await _sessionFor(data)),
      FirebaseFailure(:final error, :final message, :final detail) =>
        FirebaseFailure(error, message: message, detail: detail),
    };
  }

  @override
  Future<AuthResult<void>> signOut() => _auth.signOut();

  Future<AdminSession> _sessionFor(AuthUserInfo user) async {
    final isAdmin = await _hasAdminDoc(user.uid);
    return AdminSession(
      uid: user.uid,
      email: user.email ?? '',
      isAdmin: isAdmin,
    );
  }

  Future<bool> _hasAdminDoc(String uid) async {
    if (!RepositoryHelpers.isValidId(uid)) return false;
    final ref = _firestore.doc(FirestoreCollections.admins, uid);
    return switch (await _firestore.getDoc(ref)) {
      FirebaseSuccess(data: _?) => true,
      FirebaseSuccess(data: null) || FirebaseFailure() => false,
    };
  }
}
