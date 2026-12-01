import 'package:equatable/equatable.dart';

/// Tek bir depolama yolunun adres çözümleme durumu (`D-29`).
final class ImageSourceState extends Equatable {
  /// Görsel kaynağı durumu oluşturur.
  const ImageSourceState({
    this.url,
    this.isResolving = false,
    this.isResolved = false,
    this.isError = false,
  });

  /// Çözülmüş indirilebilir adres; çözüldü ve `null` ise gösterilecek görsel
  /// yok (sahte veri).
  final String? url;

  /// Yol şu anda çözülüyor mu.
  final bool isResolving;

  /// Yol başarıyla çözüldü mü (`url` dolu ya da `null` olabilir).
  final bool isResolved;

  /// Yol çözülürken hata oluştu mu.
  final bool isError;

  /// Verilen alanları değişmiş kopya; [clearUrl] adresi `null` yapar.
  ImageSourceState copyWith({
    String? url,
    bool clearUrl = false,
    bool? isResolving,
    bool? isResolved,
    bool? isError,
  }) => ImageSourceState(
    url: clearUrl ? null : (url ?? this.url),
    isResolving: isResolving ?? this.isResolving,
    isResolved: isResolved ?? this.isResolved,
    isError: isError ?? this.isError,
  );

  @override
  List<Object?> get props => [url, isResolving, isResolved, isError];
}
