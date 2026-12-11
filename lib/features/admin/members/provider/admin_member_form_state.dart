import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

enum AdminMemberField { name, title, description, displayOrder }

final class AdminMemberFormState extends Equatable {
  const AdminMemberFormState({
    this.original,
    this.suggestedOrder = 0,
    this.isLoading = false,
    this.isLoadError = false,
    this.isNotFound = false,
    this.errors = const {},
    this.isSaving = false,
    this.isError = false,
    this.saved,
    this.draftId = '',
    this.imagePath,
    this.photoConsent = false,
  });

  final MemberModel? original;
  final int suggestedOrder;
  final bool isLoading;
  final bool isLoadError;
  final bool isNotFound;
  final Map<AdminMemberField, FormFieldError> errors;
  final bool isSaving;
  final bool isError;
  final MemberModel? saved;

  /// Kaydın kimliği: eklemede `load` sırasında ayrılan, düzenlemede kaydın
  /// kendi kimliği; henüz ayrılmadıysa boş (D-46). Fotoğraf bu kimliğin
  /// `members/{id}` klasörüne yüklenir.
  final String draftId;

  /// Formdaki profil fotoğrafının depolama yolu; `null` ise fotoğraf yok.
  final String? imagePath;

  /// "Üyenin açık rızası alındı" kutusu işaretli mi; fotoğraf yalnız bu
  /// `true` iken seçilir. Her form açılışında `false` başlar ve kayda
  /// yazılmaz (D-47).
  final bool photoConsent;

  /// Verilen alanları değişmiş kopya; [clearImagePath] `imagePath`'i `null`
  /// yapar.
  AdminMemberFormState copyWith({
    MemberModel? original,
    int? suggestedOrder,
    bool? isLoading,
    bool? isLoadError,
    bool? isNotFound,
    Map<AdminMemberField, FormFieldError>? errors,
    bool? isSaving,
    bool? isError,
    MemberModel? saved,
    String? draftId,
    String? imagePath,
    bool clearImagePath = false,
    bool? photoConsent,
  }) => AdminMemberFormState(
    original: original ?? this.original,
    suggestedOrder: suggestedOrder ?? this.suggestedOrder,
    isLoading: isLoading ?? this.isLoading,
    isLoadError: isLoadError ?? this.isLoadError,
    isNotFound: isNotFound ?? this.isNotFound,
    errors: errors ?? this.errors,
    isSaving: isSaving ?? this.isSaving,
    isError: isError ?? this.isError,
    saved: saved ?? this.saved,
    draftId: draftId ?? this.draftId,
    imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
    photoConsent: photoConsent ?? this.photoConsent,
  );

  @override
  List<Object?> get props => [
    original,
    suggestedOrder,
    isLoading,
    isLoadError,
    isNotFound,
    errors,
    isSaving,
    isError,
    saved,
    draftId,
    imagePath,
    photoConsent,
  ];
}
