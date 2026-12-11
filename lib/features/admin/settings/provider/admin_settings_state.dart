import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

/// Admin ayarlar formunun alanları (ekrandaki sırayla).
enum AdminSettingsField {
  /// Toplam üye sayısı.
  memberCount,

  /// Aktif üye sayısı.
  activeMemberCount,

  /// Proje sayısı.
  projectCount,

  /// İletişim e-postası.
  contactEmail,

  /// Instagram adresi.
  instagramUrl,

  /// WhatsApp bağlantısı.
  whatsappUrl,

  /// YouTube kanal adresi.
  youtubeUrl,

  /// LinkedIn sayfa adresi.
  linkedinUrl;

  /// Sosyal medya alanlarında izin verilen hostlar; diğer alanlarda boş küme.
  Set<String> get allowedHosts => switch (this) {
    AdminSettingsField.instagramUrl => const {'instagram.com'},
    AdminSettingsField.whatsappUrl => const {'wa.me', 'whatsapp.com'},
    AdminSettingsField.youtubeUrl => const {'youtube.com', 'youtu.be'},
    AdminSettingsField.linkedinUrl => const {'linkedin.com'},
    AdminSettingsField.memberCount ||
    AdminSettingsField.activeMemberCount ||
    AdminSettingsField.projectCount ||
    AdminSettingsField.contactEmail => const {},
  };
}

/// Admin ayarlar ekranının okuma, doğrulama ve kaydetme durumu.
final class AdminSettingsState extends Equatable {
  /// Ayarlar durumu oluşturur.
  const AdminSettingsState({
    this.info,
    this.errors = const {},
    this.isFetching = false,
    this.isError = false,
    this.isSaving = false,
    this.isSaveError = false,
  });

  /// Kayıtlı kulüp bilgisi (son okunan ya da kaydedilen).
  final ClubInfoModel? info;

  /// Alan başına doğrulama hataları.
  final Map<AdminSettingsField, FormFieldError> errors;

  /// Kulüp bilgisi okunuyor mu.
  final bool isFetching;

  /// Okuma hatayla sonuçlandı mı.
  final bool isError;

  /// Kaydetme işlemi sürüyor mu.
  final bool isSaving;

  /// Kaydetme hatayla sonuçlandı mı.
  final bool isSaveError;

  /// Verilen alanları değişmiş kopya.
  AdminSettingsState copyWith({
    ClubInfoModel? info,
    Map<AdminSettingsField, FormFieldError>? errors,
    bool? isFetching,
    bool? isError,
    bool? isSaving,
    bool? isSaveError,
  }) => AdminSettingsState(
    info: info ?? this.info,
    errors: errors ?? this.errors,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    isSaving: isSaving ?? this.isSaving,
    isSaveError: isSaveError ?? this.isSaveError,
  );

  @override
  List<Object?> get props => [
    info,
    errors,
    isFetching,
    isError,
    isSaving,
    isSaveError,
  ];
}
