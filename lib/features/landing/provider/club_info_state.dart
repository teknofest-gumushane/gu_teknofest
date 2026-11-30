import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

/// Kulüp bilgisinin (`ClubInfoModel`) okuma ve veri durumu.
final class ClubInfoState extends Equatable {
  /// Kulüp bilgisi durumu oluşturur.
  const ClubInfoState({
    this.info,
    this.isFetching = false,
    this.isError = false,
  });

  /// Okunan kulüp bilgisi; henüz okunmadıysa ya da hata olduysa `null`.
  final ClubInfoModel? info;

  /// Okuma işlemi sürüyor mu.
  final bool isFetching;

  /// Son okuma hatayla sonuçlandı mı.
  final bool isError;

  /// Başvurular açık mı; bilgi henüz yoksa `null`.
  bool? get isApplicationOpen => info?.isApplicationOpen;

  /// Verilen alanları değişmiş kopya.
  ClubInfoState copyWith({
    ClubInfoModel? info,
    bool? isFetching,
    bool? isError,
  }) => ClubInfoState(
    info: info ?? this.info,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
  );

  @override
  List<Object?> get props => [info, isFetching, isError];
}
