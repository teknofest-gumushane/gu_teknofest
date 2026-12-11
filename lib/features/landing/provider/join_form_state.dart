import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';

/// Takıma Katıl başvuru formunun alanları (ekrandaki sırayla).
enum JoinFormField {
  /// Ad.
  firstName,

  /// Soyad.
  lastName,

  /// Sınıf.
  classYear,

  /// Bölüm.
  department,

  /// E-posta.
  email,

  /// Telefon.
  phone,

  /// Kendinizden kısaca bahsedin (isteğe bağlı).
  about,

  /// KVKK açık rıza onay kutusu (metin alanı değil).
  kvkkConsent;

  /// Bu alan metin girişi mi.
  bool get isText => this != JoinFormField.kvkkConsent;
}

/// Takıma Katıl başvuru formunun doğrulama ve gönderim durumu.
final class JoinFormState extends Equatable {
  /// Başvuru formu durumu oluşturur.
  const JoinFormState({
    this.errors = const {},
    this.isSubmitting = false,
    this.isSubmitted = false,
    this.isError = false,
  });

  /// Alan başına doğrulama hataları.
  final Map<JoinFormField, FormFieldError> errors;

  /// Gönderim sürüyor mu.
  final bool isSubmitting;

  /// Gönderim başarıyla tamamlandı mı.
  final bool isSubmitted;

  /// Gönderim hatayla sonuçlandı mı.
  final bool isError;

  /// Verilen alanları değişmiş kopya.
  JoinFormState copyWith({
    Map<JoinFormField, FormFieldError>? errors,
    bool? isSubmitting,
    bool? isSubmitted,
    bool? isError,
  }) => JoinFormState(
    errors: errors ?? this.errors,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    isSubmitted: isSubmitted ?? this.isSubmitted,
    isError: isError ?? this.isError,
  );

  @override
  List<Object?> get props => [errors, isSubmitting, isSubmitted, isError];
}
