import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:tf_data/tf_data.dart';

/// Admin galeri listesi ekranının durumu.
final class AdminGalleryState extends Equatable {
  /// Galeri listesi durumu oluşturur.
  const AdminGalleryState({
    this.items = const [],
    this.showDeleted = false,
    this.isFetching = false,
    this.isError = false,
    this.hasFetched = false,
    this.busyIds = const {},
    this.uploads = const [],
    this.isUploading = false,
  });

  /// Ekranda gösterilen galeri öğeleri (canlı ya da silinmiş).
  final List<GalleryItemModel> items;

  /// "Silinenleri göster" anahtarı açık mı.
  final bool showDeleted;

  /// Liste okuma sürüyor mu.
  final bool isFetching;

  /// Son okuma hatayla sonuçlandı mı.
  final bool isError;

  /// En az bir kez okuma tamamlandı mı.
  final bool hasFetched;

  /// Silme veya geri alma işlemi süren kayıt kimlikleri.
  final Set<String> busyIds;

  /// Toplu görsel eklemenin satırları, seçim sırasıyla.
  final List<ImageBatchEntry> uploads;

  /// Toplu görsel ekleme sürüyor mu.
  final bool isUploading;

  /// Verilen alanları değişmiş kopya.
  AdminGalleryState copyWith({
    List<GalleryItemModel>? items,
    bool? showDeleted,
    bool? isFetching,
    bool? isError,
    bool? hasFetched,
    Set<String>? busyIds,
    List<ImageBatchEntry>? uploads,
    bool? isUploading,
  }) => AdminGalleryState(
    items: items ?? this.items,
    showDeleted: showDeleted ?? this.showDeleted,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    hasFetched: hasFetched ?? this.hasFetched,
    busyIds: busyIds ?? this.busyIds,
    uploads: uploads ?? this.uploads,
    isUploading: isUploading ?? this.isUploading,
  );

  @override
  List<Object?> get props => [
    items,
    showDeleted,
    isFetching,
    isError,
    hasFetched,
    busyIds,
    uploads,
    isUploading,
  ];
}
