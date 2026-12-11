import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

/// Admin proje formunun doğrulanabilen alanları (ekrandaki sırayla).
enum AdminProjectField {
  /// Proje adı.
  name,

  /// Proje açıklaması.
  description,

  /// Etiket girişi.
  tags,

  /// Gösterim sırası.
  displayOrder,
}

/// Admin proje ekleme / düzenleme formunun durumu.
final class AdminProjectFormState extends Equatable {
  /// Proje formu durumu oluşturur.
  const AdminProjectFormState({
    this.original,
    this.suggestedOrder = 0,
    this.isLoading = false,
    this.isLoadError = false,
    this.isNotFound = false,
    this.tags = const [],
    this.status = ProjectStatus.active,
    this.errors = const {},
    this.isSaving = false,
    this.isError = false,
    this.saved,
    this.draftId = '',
    this.imagePath,
  });

  /// Düzenlenen kayıt; yeni proje eklemede `null`.
  final ProjectModel? original;

  /// Eklemede önerilen sıra (canlı listedeki en büyük `displayOrder + 1`,
  /// liste boşsa `0`).
  final int suggestedOrder;

  /// Form başlangıç verisi yükleniyor mu.
  final bool isLoading;

  /// Başlangıç verisi okunurken hata oluştu mu.
  final bool isLoadError;

  /// Düzenlenmek istenen kayıt canlı listede bulunamadı mı.
  final bool isNotFound;

  /// Formda seçili etiketler.
  final List<String> tags;

  /// Seçili proje durumu.
  final ProjectStatus status;

  /// Alan başına doğrulama hataları.
  final Map<AdminProjectField, FormFieldError> errors;

  /// Kaydetme işlemi sürüyor mu.
  final bool isSaving;

  /// Son kaydetme işlemi hatayla sonuçlandı mı.
  final bool isError;

  /// Başarıyla kaydedilen proje; henüz kaydedilmediyse `null`.
  final ProjectModel? saved;

  /// Kaydın kimliği: eklemede `load` sırasında ayrılan, düzenlemede kaydın
  /// kendi kimliği; henüz ayrılmadıysa boş (D-46).
  final String draftId;

  /// Formdaki kapak görselinin depolama yolu; `null` ise görsel yok.
  final String? imagePath;

  /// Verilen alanları değişmiş kopya; [clearImagePath] `imagePath`'i `null`
  /// yapar.
  AdminProjectFormState copyWith({
    ProjectModel? original,
    int? suggestedOrder,
    bool? isLoading,
    bool? isLoadError,
    bool? isNotFound,
    List<String>? tags,
    ProjectStatus? status,
    Map<AdminProjectField, FormFieldError>? errors,
    bool? isSaving,
    bool? isError,
    ProjectModel? saved,
    String? draftId,
    String? imagePath,
    bool clearImagePath = false,
  }) => AdminProjectFormState(
    original: original ?? this.original,
    suggestedOrder: suggestedOrder ?? this.suggestedOrder,
    isLoading: isLoading ?? this.isLoading,
    isLoadError: isLoadError ?? this.isLoadError,
    isNotFound: isNotFound ?? this.isNotFound,
    tags: tags ?? this.tags,
    status: status ?? this.status,
    errors: errors ?? this.errors,
    isSaving: isSaving ?? this.isSaving,
    isError: isError ?? this.isError,
    saved: saved ?? this.saved,
    draftId: draftId ?? this.draftId,
    imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
  );

  @override
  List<Object?> get props => [
    original,
    suggestedOrder,
    isLoading,
    isLoadError,
    isNotFound,
    tags,
    status,
    errors,
    isSaving,
    isError,
    saved,
    draftId,
    imagePath,
  ];
}
