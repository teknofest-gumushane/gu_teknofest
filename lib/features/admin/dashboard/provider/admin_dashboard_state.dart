import 'package:equatable/equatable.dart';

/// Admin panosu (`/admin`) özet durumu.
final class AdminDashboardState extends Equatable {
  /// Pano durumu oluşturur.
  const AdminDashboardState({
    this.upcomingEventCount = 0,
    this.pastEventCount = 0,
    this.memberCount = 0,
    this.activeMemberCount = 0,
    this.projectCount = 0,
    this.applicationCount = 0,
    this.isApplicationOpen,
    this.isFetching = false,
    this.isError = false,
    this.hasFetched = false,
  });

  /// Yaklaşan etkinlik sayısı.
  final int upcomingEventCount;

  /// Geçmiş etkinlik sayısı.
  final int pastEventCount;

  /// Toplam üye sayısı (pasifler dahil).
  final int memberCount;

  /// Aktif üye sayısı.
  final int activeMemberCount;

  /// Proje sayısı.
  final int projectCount;

  /// Başvuru sayısı.
  final int applicationCount;

  /// Başvurular açık mı; henüz okunmadıysa `null`.
  final bool? isApplicationOpen;

  /// Okuma sürüyor mu.
  final bool isFetching;

  /// Son okuma hata verdi mi.
  final bool isError;

  /// En az bir başarılı okuma tamamlandı mı.
  final bool hasFetched;

  /// Verilen alanları güncellenmiş yeni kopya döner.
  AdminDashboardState copyWith({
    int? upcomingEventCount,
    int? pastEventCount,
    int? memberCount,
    int? activeMemberCount,
    int? projectCount,
    int? applicationCount,
    bool? isApplicationOpen,
    bool clearApplicationOpen = false,
    bool? isFetching,
    bool? isError,
    bool? hasFetched,
  }) => AdminDashboardState(
    upcomingEventCount: upcomingEventCount ?? this.upcomingEventCount,
    pastEventCount: pastEventCount ?? this.pastEventCount,
    memberCount: memberCount ?? this.memberCount,
    activeMemberCount: activeMemberCount ?? this.activeMemberCount,
    projectCount: projectCount ?? this.projectCount,
    applicationCount: applicationCount ?? this.applicationCount,
    isApplicationOpen: clearApplicationOpen
        ? null
        : (isApplicationOpen ?? this.isApplicationOpen),
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
    hasFetched: hasFetched ?? this.hasFetched,
  );

  @override
  List<Object?> get props => [
    upcomingEventCount,
    pastEventCount,
    memberCount,
    activeMemberCount,
    projectCount,
    applicationCount,
    isApplicationOpen,
    isFetching,
    isError,
    hasFetched,
  ];
}
