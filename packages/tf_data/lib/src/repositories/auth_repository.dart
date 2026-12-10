import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/models/admin_session.dart';

/// Yönetici oturum ve kimlik doğrulama sözleşmesi.
abstract interface class AuthRepository {
  /// Oturum değişimleri; dinleyene önce güncel durum gelir. Oturum yoksa
  /// `null`.
  Stream<AdminSession?> watchSession();

  /// E-posta ve şifreyle giriş. Başarıda oturum (yönetici olmayabilir:
  /// `isAdmin`).
  Future<AuthResult<AdminSession>> signIn({
    required String email,
    required String password,
  });

  /// Oturumu kapatır.
  Future<AuthResult<void>> signOut();
}
