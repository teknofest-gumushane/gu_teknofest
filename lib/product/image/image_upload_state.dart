import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';

/// Tek görsel seçme ve yükleme durumu (D-46).
final class ImageUploadState extends Equatable {
  /// Yükleme durumunu oluşturur.
  const ImageUploadState({
    this.isPicking = false,
    this.isUploading = false,
    this.progress = 0,
    this.error,
  });

  /// Dosya seçici açık mı.
  final bool isPicking;

  /// Seçilen dosya yükleniyor mu.
  final bool isUploading;

  /// Yükleme oranı (0–1).
  final double progress;

  /// Son denemenin hatası; yoksa `null`.
  final ImageUploadError? error;

  /// Seçim ya da yükleme sürüyor mu.
  bool get isBusy => isPicking || isUploading;

  /// Verilen alanları değişmiş kopya; [clearError] hatayı `null` yapar.
  ImageUploadState copyWith({
    bool? isPicking,
    bool? isUploading,
    double? progress,
    ImageUploadError? error,
    bool clearError = false,
  }) => ImageUploadState(
    isPicking: isPicking ?? this.isPicking,
    isUploading: isUploading ?? this.isUploading,
    progress: progress ?? this.progress,
    error: clearError ? null : (error ?? this.error),
  );

  @override
  List<Object?> get props => [isPicking, isUploading, progress, error];
}
