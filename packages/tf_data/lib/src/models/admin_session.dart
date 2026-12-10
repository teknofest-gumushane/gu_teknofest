import 'package:equatable/equatable.dart';

/// Oturumdaki kullanıcı; [isAdmin] `admins/{uid}` izin listesinden gelir.
final class AdminSession extends Equatable {
  /// Oturum bilgisi oluşturur.
  const AdminSession({
    required this.uid,
    required this.email,
    required this.isAdmin,
  });

  /// Kullanıcının benzersiz kimliği.
  final String uid;

  /// E-posta/şifre hesabında dolu; yoksa `''`.
  final String email;

  /// Yönetici izin listesinde yer alıyor mu.
  final bool isAdmin;

  @override
  List<Object?> get props => [uid, email, isAdmin];
}
