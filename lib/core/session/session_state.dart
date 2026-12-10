import 'package:equatable/equatable.dart';

/// Oturum durumu.
enum AuthStatus {
  /// İlk oturum akışı henüz gelmedi.
  unknown,

  /// Giriş yapılmamış (ziyaretçi).
  signedOut,

  /// Oturum açık (yönetici olup olmadığı [SessionState.isAdmin] alanındadır).
  signedIn,
}

/// Uygulama genelindeki oturum bilgisi. Yönlendirme korumaları ve admin
/// ekranları bunu izler.
final class SessionState extends Equatable {
  /// Oturum durumu oluşturur.
  const SessionState({
    this.status = AuthStatus.signedOut,
    this.uid,
    this.email,
    this.isAdmin = false,
  });

  /// Giriş durumu.
  final AuthStatus status;

  /// Giriş yapan kullanıcının kimliği; giriş yoksa `null`.
  final String? uid;

  /// Giriş yapan kullanıcının e-posta adresi; giriş yoksa `null`.
  final String? email;

  /// Yönetici izin listesinde yer alıyor mu.
  final bool isAdmin;

  /// Oturum açık mı.
  bool get isSignedIn => status == AuthStatus.signedIn;

  /// Yönetici olarak oturum açık mı.
  bool get isAdminSignedIn => isSignedIn && isAdmin;

  /// Verilen alanları değişmiş kopya; [clearUid] / [clearEmail] ilgili alanı
  /// `null` yapar.
  SessionState copyWith({
    AuthStatus? status,
    String? uid,
    String? email,
    bool? isAdmin,
    bool clearUid = false,
    bool clearEmail = false,
  }) => SessionState(
    status: status ?? this.status,
    uid: clearUid ? null : (uid ?? this.uid),
    email: clearEmail ? null : (email ?? this.email),
    isAdmin: isAdmin ?? this.isAdmin,
  );

  @override
  List<Object?> get props => [status, uid, email, isAdmin];
}
