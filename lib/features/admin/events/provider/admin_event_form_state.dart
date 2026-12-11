import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:tf_data/tf_data.dart';

enum AdminEventField { name, description, date, time, location, place }

final class AdminEventFormState extends Equatable {
  const AdminEventFormState({
    this.original,
    this.isLoading = false,
    this.isLoadError = false,
    this.isNotFound = false,
    this.errors = const {},
    this.isSaving = false,
    this.isError = false,
    this.saved,
    this.draftId = '',
    this.images = const [],
    this.uploads = const [],
    this.isUploading = false,
  });

  final EventModel? original;
  final bool isLoading;
  final bool isLoadError;
  final bool isNotFound;
  final Map<AdminEventField, FormFieldError> errors;
  final bool isSaving;
  final bool isError;
  final EventModel? saved;

  /// Görsellerin yüklendiği kimlik: eklemede `newEventId()` ile ayrılır,
  /// düzenlemede kaydın kimliğidir (D-46).
  final String draftId;

  /// Formdaki görseller; "Kaydet" ile kaydın `images` alanına yazılır.
  final List<EventImageModel> images;

  /// Toplu görsel eklemenin satırları, seçim sırasıyla.
  final List<ImageBatchEntry> uploads;

  /// Toplu görsel ekleme sürüyor mu.
  final bool isUploading;

  AdminEventFormState copyWith({
    EventModel? original,
    bool? isLoading,
    bool? isLoadError,
    bool? isNotFound,
    Map<AdminEventField, FormFieldError>? errors,
    bool? isSaving,
    bool? isError,
    EventModel? saved,
    String? draftId,
    List<EventImageModel>? images,
    List<ImageBatchEntry>? uploads,
    bool? isUploading,
  }) => AdminEventFormState(
    original: original ?? this.original,
    isLoading: isLoading ?? this.isLoading,
    isLoadError: isLoadError ?? this.isLoadError,
    isNotFound: isNotFound ?? this.isNotFound,
    errors: errors ?? this.errors,
    isSaving: isSaving ?? this.isSaving,
    isError: isError ?? this.isError,
    saved: saved ?? this.saved,
    draftId: draftId ?? this.draftId,
    images: images ?? this.images,
    uploads: uploads ?? this.uploads,
    isUploading: isUploading ?? this.isUploading,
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
    draftId,
    images,
    uploads,
    isUploading,
  ];
}
