import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

/// Admin galeri düzenleme formunun doğrulanabilen alanları (ekrandaki sırayla).
enum AdminGalleryField {
  /// Görsel başlığı.
  title,

  /// Görsel açıklaması.
  description,

  /// Gösterim sırası.
  displayOrder,
}

/// Admin galeri öğesi düzenleme formunun durumu.
final class AdminGalleryFormState extends Equatable {
  /// Galeri formu durumu oluşturur.
  const AdminGalleryFormState({
    this.original,
    this.isLoading = false,
    this.isLoadError = false,
    this.isNotFound = false,
    this.errors = const {},
    this.isSaving = false,
    this.isError = false,
    this.saved,
    this.imagePath,
  });

  /// Düzenlenen galeri kaydı (`load` sonrası dolar).
  final GalleryItemModel? original;

  /// Kayıt yükleniyor mu.
  final bool isLoading;

  /// Kayıt okunurken hata oluştu mu.
  final bool isLoadError;

  /// Düzenlenmek istenen kayıt canlı listede bulunamadı mı.
  final bool isNotFound;

  /// Alan başına doğrulama hataları.
  final Map<AdminGalleryField, FormFieldError> errors;

  /// Kaydetme işlemi sürüyor mu.
  final bool isSaving;

  /// Son kaydetme işlemi hatayla sonuçlandı mı.
  final bool isError;

  /// Başarıyla kaydedilen galeri öğesi; henüz kaydedilmediyse `null`.
  final GalleryItemModel? saved;

  /// Formdaki görselin depolama yolu (`load`'da kayıttan; değiştirilince
  /// yeni yol). Kayda "Kaydet" ile yazılır.
  final String? imagePath;

  /// Verilen alanları değişmiş kopya.
  AdminGalleryFormState copyWith({
    GalleryItemModel? original,
    bool? isLoading,
    bool? isLoadError,
    bool? isNotFound,
    Map<AdminGalleryField, FormFieldError>? errors,
    bool? isSaving,
    bool? isError,
    GalleryItemModel? saved,
    String? imagePath,
  }) => AdminGalleryFormState(
    original: original ?? this.original,
    isLoading: isLoading ?? this.isLoading,
    isLoadError: isLoadError ?? this.isLoadError,
    isNotFound: isNotFound ?? this.isNotFound,
    errors: errors ?? this.errors,
    isSaving: isSaving ?? this.isSaving,
    isError: isError ?? this.isError,
    saved: saved ?? this.saved,
    imagePath: imagePath ?? this.imagePath,
  );

  @override
  List<Object?> get props => [
    original,
    isLoading,
    isLoadError,
    isNotFound,
    errors,
    isSaving,
    isError,
    saved,
    imagePath,
  ];
}
