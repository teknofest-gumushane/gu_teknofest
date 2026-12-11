import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/gallery/provider/admin_gallery_state.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/image/image_file_picker.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_gallery_view_model.g.dart';

/// Admin galeri listesini okuyan, toplu görsel ekleyen, silen ve geri alan
/// view model.
@riverpod
final class AdminGalleryViewModel extends _$AdminGalleryViewModel
    with ProjectDependencyMixin {
  int _requestId = 0;

  /// Toplu ekleme (seçim dahil) sürüyor mu; seçici açıkken ikinci çağrıyı
  /// da engeller.
  bool _isAdding = false;

  @override
  AdminGalleryState build() => const AdminGalleryState();

  /// Aktif görünüme (canlı ya da silinmiş) göre galeri kayıtlarını okur.
  /// Okuma sürüyorsa ikinci isteği başlatmaz.
  Future<void> fetch() async {
    if (state.isFetching) return;
    await _loadCurrent(showDeleted: state.showDeleted);
  }

  /// "Silinenleri göster" geçişini yapar ve ilgili listeyi okur.
  Future<void> setShowDeleted(bool value) async {
    if (value == state.showDeleted) return;
    state = state.copyWith(
      showDeleted: value,
      items: const [],
      isError: false,
      hasFetched: false,
    );
    await _loadCurrent(showDeleted: value);
  }

  Future<void> _loadCurrent({required bool showDeleted}) async {
    final requestId = ++_requestId;
    state = state.copyWith(isFetching: true, isError: false);

    final result = showDeleted
        ? await galleryRepository.fetchDeletedGalleryItems()
        : await galleryRepository.fetchGallery();
    if (!ref.mounted || requestId != _requestId) return;

    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        items: List.unmodifiable(data),
        isFetching: false,
        isError: false,
        hasFetched: true,
      ),
      FirebaseFailure() => state.copyWith(
        isFetching: false,
        isError: true,
        hasFetched: true,
      ),
    };
  }

  /// Görselleri seçtirir, sırayla yükler ve her biri için galeri kaydı oluşturur.
  /// Seçim yoksa ya da meşgulse null.
  ///
  /// En çok `Limits.imageBatchMaxCount` görsel yüklenir; fazlası kesilir ve
  /// özet `truncated` olur. Her dosya için kimlik ayrılır, görsel o kimliğin
  /// klasörüne yüklenir ve kayıt başlıksız, sıranın sonuna eklenir (D-47).
  /// Yüklenip kaydı oluşturulamayan dosya Storage'da kalır.
  Future<ImageBatchSummary?> addImages() async {
    if (_isAdding || state.isUploading || state.showDeleted) return null;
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
    if (state.isUploading || state.showDeleted) return null;

    final truncated = picked.length > maxCount;
    final files = List<PickedImage>.unmodifiable(picked.take(maxCount));

    state = state.copyWith(
      uploads: List.unmodifiable([
        for (final file in files) ImageBatchEntry(name: file.name),
      ]),
      isUploading: true,
    );

    var order = _nextDisplayOrder();
    var removed = 0;
    for (var i = 0; i < files.length; i++) {
      final index = i - removed;
      final id = galleryRepository.newGalleryItemId();
      _updateEntry(
        index,
        (entry) =>
            entry.copyWith(status: ImageBatchStatus.uploading, progress: 0),
      );

      final upload = await imageUploadRepository.uploadImage(
        owner: ImageOwner.gallery(id),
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
          final created = await galleryRepository.createGalleryItem(
            GalleryItemModel(id: id, imagePath: path, displayOrder: order),
          );
          if (!ref.mounted) return null;
          switch (created) {
            case FirebaseSuccess():
              _updateEntry(
                index,
                (entry) => entry.copyWith(
                  status: ImageBatchStatus.done,
                  progress: 1,
                  path: path,
                ),
              );
              if (order < Limits.displayOrderMax) order++;
            case FirebaseFailure():
              _updateEntry(
                index,
                (entry) => entry.copyWith(
                  status: ImageBatchStatus.failed,
                  error: ImageUploadError.failed,
                ),
              );
          }
      }
    }

    state = state.copyWith(isUploading: false);
    final uploads = state.uploads;
    final summary = ImageBatchSummary(
      done: uploads.where((e) => e.status == ImageBatchStatus.done).length,
      failed: uploads.where((e) => e.status == ImageBatchStatus.failed).length,
      truncated: truncated,
    );
    await fetch();
    if (!ref.mounted) return null;
    return summary;
  }

  /// Yükleme listesini temizler (yükleme sürerken bir şey yapmaz).
  void clearUploads() {
    if (state.isUploading || state.uploads.isEmpty) return;
    state = state.copyWith(uploads: const []);
  }

  /// Canlı listedeki en büyük sıra + 1 (liste boşsa 0), en çok
  /// `Limits.displayOrderMax`.
  int _nextDisplayOrder() {
    if (state.items.isEmpty) return 0;
    var maxOrder = state.items.first.displayOrder;
    for (final item in state.items) {
      if (item.displayOrder > maxOrder) maxOrder = item.displayOrder;
    }
    final next = maxOrder + 1;
    return next > Limits.displayOrderMax ? Limits.displayOrderMax : next;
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

  /// [id] kimlikli galeri kaydını silinmiş işaretler (soft delete, D-10).
  Future<bool> softDelete(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await galleryRepository.softDeleteGalleryItem(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          items: state.showDeleted
              ? state.items
              : List.unmodifiable(state.items.where((item) => item.id != id)),
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure() => () {
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }

  /// [id] kimlikli silinmiş galeri kaydını geri alır.
  Future<bool> restore(String id) async {
    if (state.busyIds.contains(id)) return false;
    state = state.copyWith(busyIds: Set.unmodifiable({...state.busyIds, id}));

    final result = await galleryRepository.restoreGalleryItem(id);
    if (!ref.mounted) return false;

    final nextBusy = Set<String>.of(state.busyIds)..remove(id);
    return switch (result) {
      FirebaseSuccess() => () {
        state = state.copyWith(
          items: state.showDeleted
              ? List.unmodifiable(state.items.where((item) => item.id != id))
              : state.items,
          busyIds: Set.unmodifiable(nextBusy),
        );
        return true;
      }(),
      FirebaseFailure() => () {
        state = state.copyWith(busyIds: Set.unmodifiable(nextBusy));
        return false;
      }(),
    };
  }
}
