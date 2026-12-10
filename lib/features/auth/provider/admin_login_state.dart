import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';

/// Yönetici giriş formunun alanları.
enum AdminLoginField {
  /// E-posta alanı.
  email,

  /// Şifre alanı.
  password,
}

/// Yönetici girişinde formun üstünde gösterilen sunucu ya da kilit hataları.
enum AdminLoginError {
  /// E-posta ya da şifre hatalı.
  invalidCredentials,

  /// Arka arkaya hatalı denemeler nedeniyle geçici kilit.
  lockedOut,

  /// Hesap yönetici izin listesinde değil.
  notAdmin,

  /// Hesap devre dışı bırakılmış.
  userDisabled,

  /// Çok fazla deneme (sunucu sınırı).
  tooManyRequests,

  /// Ağ bağlantısı yok.
  network,

  /// Diğer hatalar.
  unknown,
}

/// Yönetici giriş ekranının durumu. Şifre burada tutulmaz.
final class AdminLoginState extends Equatable {
  /// Giriş durumu oluşturur.
  const AdminLoginState({
    this.errors = const {},
    this.isSubmitting = false,
    this.error,
    this.lockedFor,
  });

  /// Alan bazlı doğrulama hataları.
  final Map<AdminLoginField, FormFieldError> errors;

  /// Giriş isteği sürüyor mu.
  final bool isSubmitting;

  /// Sunucu ya da kilit hatası; yoksa `null`.
  final AdminLoginError? error;

  /// Yalnızca [AdminLoginError.lockedOut] iken dolu kalan kilit süresi.
  final Duration? lockedFor;

  /// Verilen alanları değişmiş kopya; [clearError] hem [error] hem [lockedFor]
  /// alanlarını `null` yapar.
  AdminLoginState copyWith({
    Map<AdminLoginField, FormFieldError>? errors,
    bool? isSubmitting,
    AdminLoginError? error,
    Duration? lockedFor,
    bool clearError = false,
  }) => AdminLoginState(
    errors: errors ?? this.errors,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    error: clearError ? null : (error ?? this.error),
    lockedFor: clearError ? null : (lockedFor ?? this.lockedFor),
  );

  @override
  List<Object?> get props => [errors, isSubmitting, error, lockedFor];
}
