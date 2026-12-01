import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

/// Galeri bölümünün okuma ve görsel listesi durumu.
final class GalleryState extends Equatable {
  /// Galeri durumu oluşturur.
  const GalleryState({
    this.items = const [],
    this.isFetching = false,
    this.isError = false,
  });

  /// Sıralı galeri öğeleri (`displayOrder` sırasıyla).
  final List<GalleryItemModel> items;

  /// Okuma işlemi sürüyor mu.
  final bool isFetching;

  /// Son okuma hatayla sonuçlandı mı.
  final bool isError;

  /// Verilen alanları değişmiş kopya.
  GalleryState copyWith({
    List<GalleryItemModel>? items,
    bool? isFetching,
    bool? isError,
  }) => GalleryState(
    items: items ?? this.items,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
  );

  @override
  List<Object?> get props => [items, isFetching, isError];
}
