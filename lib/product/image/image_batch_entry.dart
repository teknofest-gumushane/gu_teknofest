import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';

/// Toplu yüklemede bir satırın durumu.
enum ImageBatchStatus {
  /// Sırada bekliyor.
  pending,

  /// Yükleniyor.
  uploading,

  /// Yüklendi.
  done,

  /// Yüklenemedi.
  failed,
}

/// Toplu yükleme listesinin bir satırı (galeri ve etkinlik toplu yüklemeleri).
final class ImageBatchEntry extends Equatable {
  /// Satırı oluşturur.
  const ImageBatchEntry({
    required this.name,
    this.status = ImageBatchStatus.pending,
    this.progress = 0,
    this.error,
    this.path,
  });

  /// Dosya adı (yalnız gösterim).
  final String name;

  /// Satırın durumu.
  final ImageBatchStatus status;

  /// Yükleme oranı (0–1).
  final double progress;

  /// [ImageBatchStatus.failed] ise hata.
  final ImageUploadError? error;

  /// [ImageBatchStatus.done] ise yüklenen yol.
  final String? path;

  /// Verilen alanları değişmiş kopya.
  ImageBatchEntry copyWith({
    ImageBatchStatus? status,
    double? progress,
    ImageUploadError? error,
    String? path,
  }) => ImageBatchEntry(
    name: name,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    error: error ?? this.error,
    path: path ?? this.path,
  );

  @override
  List<Object?> get props => [name, status, progress, error, path];
}

/// Toplu yüklemenin sonucu.
final class ImageBatchSummary extends Equatable {
  /// Özeti oluşturur.
  const ImageBatchSummary({
    required this.done,
    required this.failed,
    this.truncated = false,
  });

  /// Yüklenen görsel sayısı.
  final int done;

  /// Yüklenemeyen görsel sayısı.
  final int failed;

  /// Seçim `Limits.imageBatchMaxCount`'ta kesildi mi.
  final bool truncated;

  @override
  List<Object?> get props => [done, failed, truncated];
}
