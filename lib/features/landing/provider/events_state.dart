import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

/// Etkinlikler bölümünün okuma ve liste durumu.
final class EventsState extends Equatable {
  /// Etkinlikler durumu oluşturur.
  const EventsState({
    this.upcoming = const [],
    this.past = const [],
    this.isFetching = false,
    this.isError = false,
    this.hasFetched = false,
    this.isPastExpanded = false,
  });

  /// Geçmiş etkinliklerden ilk açılışta gösterilen en fazla kayıt sayısı;
  /// kalanlar "Tümünü göster" ile açılır.
  static const int pastPreviewCount = 6;

  /// Yaklaşan etkinlikler, en yakın tarih önce.
  final List<EventModel> upcoming;

  /// Geçmiş etkinlikler, en yeni önce.
  final List<EventModel> past;

  /// Okuma işlemi sürüyor mu.
  final bool isFetching;

  /// Son okuma hatayla sonuçlandı mı.
  final bool isError;

  /// En az bir okuma denemesi tamamlandı mı.
  final bool hasFetched;

  /// Geçmiş etkinliklerin tamamı açıldı mı ("Tümünü göster").
  final bool isPastExpanded;

  /// Hem yaklaşan hem geçmiş etkinlik listesi boş mu.
  bool get isEmpty => upcoming.isEmpty && past.isEmpty;

  /// Gizli kalan geçmiş etkinlik var mı ("Tümünü göster" butonu görünür).
  bool get hasHiddenPast => !isPastExpanded && past.length > pastPreviewCount;

  /// Zaman çizelgesinde gösterilen geçmiş etkinlikler: açılmadıysa ilk
  /// [pastPreviewCount] kayıt, açıldıysa tamamı.
  List<EventModel> get visiblePast =>
      hasHiddenPast ? past.take(pastPreviewCount).toList() : past;

  /// Verilen alanları değişmiş kopya.
  EventsState copyWith({
    List<EventModel>? upcoming,
    List<EventModel>? past,
    bool? isFetching,
    bool? isError,
    bool? hasFetched,
    bool? isPastExpanded,
  }) => EventsState(
    upcoming: upcoming ?? this.upcoming,
    past: past ?? this.past,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    hasFetched: hasFetched ?? this.hasFetched,
    isPastExpanded: isPastExpanded ?? this.isPastExpanded,
  );

  @override
  List<Object?> get props => [
    upcoming,
    past,
    isFetching,
    isError,
    hasFetched,
    isPastExpanded,
  ];
}
