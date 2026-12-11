import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/image/image_file_picker.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_event_form_view_model.g.dart';

@riverpod
final class AdminEventFormViewModel extends _$AdminEventFormViewModel
    with ProjectDependencyMixin, FormValidationMixin<AdminEventField> {
  /// Toplu ekleme (seçim dahil) sürüyor mu; seçici açıkken ikinci çağrıyı
  /// da engeller.
  bool _isAdding = false;

  @override
  AdminEventFormState build() => const AdminEventFormState();

  /// Yeni etkinlik için görsel klasörü kimliğini ayırır (`newEventId()`);
  /// kimlik zaten varsa bir şey yapmaz. Kayıt "Kaydet" ile bu kimlikle
  /// oluşturulur (D-46).
  void startNew() {
    if (state.draftId.isNotEmpty) return;
    state = state.copyWith(draftId: eventRepository.newEventId());
  }

  /// [id] kimlikli etkinliği okur; bulunursa `draftId` kaydın kimliği,
  /// `images` kaydın görselleri olur.
  Future<void> load(String id) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      isLoadError: false,
      isNotFound: false,
    );
    final result = await eventRepository.fetchEvents();
    if (!ref.mounted) return;
    switch (result) {
      case FirebaseFailure():
        state = state.copyWith(isLoading: false, isLoadError: true);
      case FirebaseSuccess(:final data):
        final matches = data.where((event) => event.id == id);
        if (matches.isEmpty) {
          state = state.copyWith(isLoading: false, isNotFound: true);
        } else {
          final match = matches.first;
          state = state.copyWith(
            isLoading: false,
            original: match,
            draftId: match.id,
            images: List.unmodifiable(match.images),
          );
        }
    }
  }

  Future<void> save({
    required String name,
    required String description,
    required DateTime? date,
    required int? hour,
    required int? minute,
    required String location,
    required String place,
  }) async {
    if (state.isSaving || state.isUploading) return;
    final errors = validateFields({
      AdminEventField.name: () => lengthError(
        name,
        min: Limits.nameMinLength,
        max: Limits.shortTextMaxLength,
      ),
      AdminEventField.description: () =>
          lengthError(description, min: 0, max: Limits.longTextMaxLength),
      AdminEventField.date: () => date == null ? FormFieldError.required : null,
      AdminEventField.time: () =>
          hour == null || minute == null ? FormFieldError.required : null,
      AdminEventField.location: () =>
          lengthError(location, min: 0, max: Limits.shortTextMaxLength),
      AdminEventField.place: () =>
          lengthError(place, min: 0, max: Limits.shortTextMaxLength),
    });
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: Map.unmodifiable(errors), isError: false);
      return;
    }
    final selectedDate = date!;
    final eventTime = TfDateTimeX.istanbulToUtc(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      hour!,
      minute!,
    );
    state = state.copyWith(errors: const {}, isSaving: true, isError: false);
    final original = state.original;
    final images = List<EventImageModel>.unmodifiable(state.images);
    final FirestoreResult<EventModel> result;
    if (original != null) {
      result = await eventRepository.saveEvent(
        original.copyWith(
          name: name.trim(),
          description: description.trim(),
          eventTime: eventTime,
          location: location.trim(),
          place: place.trim(),
          images: images,
        ),
      );
    } else {
      startNew();
      result = await eventRepository.createEvent(
        EventModel(
          id: state.draftId,
          name: name.trim(),
          description: description.trim(),
          eventTime: eventTime,
          location: location.trim(),
          place: place.trim(),
          images: images,
        ),
      );
    }
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        isSaving: false,
        isError: false,
        saved: data,
      ),
      FirebaseFailure() => state.copyWith(isSaving: false, isError: true),
    };
  }

  /// Görselleri seçtirir, sırayla `draftId` klasörüne yükler ve her başarılı
  /// yüklemeyi `images`'ın sonuna ekler; kayıt yazılmaz ("Kaydet" yazar).
  /// Seçim yoksa, kimlik ayrılmadıysa ya da meşgulse null.
  ///
  /// En çok `Limits.imageBatchMaxCount` görsel yüklenir; fazlası kesilir ve
  /// özet `truncated` olur (D-47).
  Future<ImageBatchSummary?> addImages() async {
    if (_isAdding || state.isUploading || state.isSaving) return null;
    if (state.draftId.isEmpty) return null;
    _isAdding = true;
    try {
      return await _addImages();
    } finally {
      _isAdding = false;
    }
  }

  Future<ImageBatchSummary?> _addImages() async {
    const maxCount = Limits.imageBatchMaxCount;
    // Seçici en çok `limit` dosya döner; fazlasını görebilmek için bir
    // fazlası istenir, yüklenen en çok [maxCount] olur.
    final picked = await imageFilePicker.pickImages(limit: maxCount + 1);
    if (!ref.mounted || picked.isEmpty) return null;
    if (state.isUploading || state.isSaving) return null;

    final truncated = picked.length > maxCount;
    final files = List<PickedImage>.unmodifiable(picked.take(maxCount));
    final owner = ImageOwner.event(state.draftId);

    state = state.copyWith(
      uploads: List.unmodifiable([
        for (final file in files) ImageBatchEntry(name: file.name),
      ]),
      isUploading: true,
    );

    var removed = 0;
    for (var i = 0; i < files.length; i++) {
      final index = i - removed;
      _updateEntry(
        index,
        (entry) =>
            entry.copyWith(status: ImageBatchStatus.uploading, progress: 0),
      );

      final upload = await imageUploadRepository.uploadImage(
        owner: owner,
        bytes: files[i].bytes,
        onProgress: (fraction) {
          if (!ref.mounted) return;
          _updateEntry(index, (entry) => entry.copyWith(progress: fraction));
        },
      );
      if (!ref.mounted) return null;

      switch (upload) {
        case FirebaseFailure(:final error):
          final uploadError = ImageUploadError.fromStorageError(error);
          if (uploadError == null) {
            _removeEntry(index);
            removed++;
          } else {
            _updateEntry(
              index,
              (entry) => entry.copyWith(
                status: ImageBatchStatus.failed,
                error: uploadError,
              ),
            );
          }
        case FirebaseSuccess(data: final path):
          state = state.copyWith(
            images: List.unmodifiable([
              ...state.images,
              EventImageModel(path: path),
            ]),
          );
          _updateEntry(
            index,
            (entry) => entry.copyWith(
              status: ImageBatchStatus.done,
              progress: 1,
              path: path,
            ),
          );
      }
    }

    state = state.copyWith(isUploading: false);
    final uploads = state.uploads;
    return ImageBatchSummary(
      done: uploads.where((e) => e.status == ImageBatchStatus.done).length,
      failed: uploads.where((e) => e.status == ImageBatchStatus.failed).length,
      truncated: truncated,
    );
  }

  /// Yükleme listesini temizler (yükleme sürerken bir şey yapmaz).
  void clearUploads() {
    if (state.isUploading || state.uploads.isEmpty) return;
    state = state.copyWith(uploads: const []);
  }

  /// [index]'teki görselin başlığını ve açıklamasını değiştirir; boşlukları
  /// kırpılmış boş metin `null` olur.
  void updateImage(
    int index, {
    required String title,
    required String description,
  }) {
    final images = state.images;
    if (index < 0 || index >= images.length) return;
    final next = List<EventImageModel>.of(images);
    next[index] = EventImageModel(
      path: images[index].path,
      title: _textOrNull(title),
      description: _textOrNull(description),
    );
    state = state.copyWith(images: List.unmodifiable(next));
  }

  /// [index]'teki görseli listeden çıkarır; dosya Storage'da kalır (D-47).
  void removeImage(int index) {
    final images = state.images;
    if (index < 0 || index >= images.length) return;
    final next = List<EventImageModel>.of(images)..removeAt(index);
    state = state.copyWith(images: List.unmodifiable(next));
  }

  String? _textOrNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _updateEntry(
    int index,
    ImageBatchEntry Function(ImageBatchEntry entry) update,
  ) {
    final uploads = state.uploads;
    if (index < 0 || index >= uploads.length) return;
    final next = List<ImageBatchEntry>.of(uploads);
    next[index] = update(next[index]);
    state = state.copyWith(uploads: List.unmodifiable(next));
  }

  void _removeEntry(int index) {
    final uploads = state.uploads;
    if (index < 0 || index >= uploads.length) return;
    final next = List<ImageBatchEntry>.of(uploads)..removeAt(index);
    state = state.copyWith(uploads: List.unmodifiable(next));
  }

  void clearError(AdminEventField field) {
    if (!state.errors.containsKey(field)) return;
    final next = Map<AdminEventField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(next));
  }
}
