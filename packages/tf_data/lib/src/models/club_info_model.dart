import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:tf_data/src/constants/firestore_fields.dart';
import 'package:tf_data/src/utils/json_converters.dart';

part 'club_info_model.g.dart';

/// Kulüp bilgisi — `clubInfo/main` tek belgesi.
///
/// Ana sayfadaki istatistik kartını, başvuru durumunu ve iletişim/sosyal medya
/// adreslerini (`D-38`) besler. Sayılar hesaplanmaz; admin panelinden elle
/// girilir.
@JsonSerializable()
final class ClubInfoModel extends Equatable {
  /// Kulüp bilgisi oluşturur.
  const ClubInfoModel({
    this.logoPath,
    this.memberCount = 0,
    this.activeMemberCount = 0,
    this.projectCount = 0,
    this.isApplicationOpen = false,
    this.updatedAt,
    this.contactEmail,
    this.instagramUrl,
    this.whatsappUrl,
    this.youtubeUrl,
    this.linkedinUrl,
    this.nsosyalUrl,
  });

  /// Firestore belge verisinden üretir.
  factory ClubInfoModel.fromJson(Map<String, Object?> json) =>
      _$ClubInfoModelFromJson(json);

  /// Kulüp logosunun depolama yolu; yüklenmediyse `null`.
  @JsonKey(name: FirestoreFields.logoPath)
  final String? logoPath;

  /// Toplam üye sayısı.
  @JsonKey(name: FirestoreFields.memberCount)
  final int memberCount;

  /// Aktif üye sayısı.
  @JsonKey(name: FirestoreFields.activeMemberCount)
  final int activeMemberCount;

  /// Proje sayısı.
  @JsonKey(name: FirestoreFields.projectCount)
  final int projectCount;

  /// Başvurular açık mı.
  @JsonKey(name: FirestoreFields.isApplicationOpen)
  final bool isApplicationOpen;

  /// Son güncelleme anı (UTC); sunucu zamanı beklenirken `null`.
  @JsonKey(name: FirestoreFields.updatedAt)
  @TimestampConverter()
  final DateTime? updatedAt;

  /// Kulübün iletişim e-posta adresi; tanımlı değilse `null`.
  @JsonKey(name: FirestoreFields.contactEmail)
  final String? contactEmail;

  /// Kulübün Instagram hesap adresi; tanımlı değilse `null`.
  @JsonKey(name: FirestoreFields.instagramUrl)
  final String? instagramUrl;

  /// Kulübün WhatsApp bağlantı adresi; tanımlı değilse `null`.
  @JsonKey(name: FirestoreFields.whatsappUrl)
  final String? whatsappUrl;

  /// Kulübün YouTube kanal adresi; tanımlı değilse `null`.
  @JsonKey(name: FirestoreFields.youtubeUrl)
  final String? youtubeUrl;

  /// Kulübün LinkedIn sayfa adresi; tanımlı değilse `null`.
  @JsonKey(name: FirestoreFields.linkedinUrl)
  final String? linkedinUrl;

  /// Kulübün NSosyal hesap adresi; tanımlı değilse `null`.
  @JsonKey(name: FirestoreFields.nsosyalUrl)
  final String? nsosyalUrl;

  /// Firestore'a yazılacak harita.
  Map<String, Object?> toJson() => _$ClubInfoModelToJson(this);

  /// Verilen alanları değişmiş kopya; `clear*` bayrakları ilgili alanı `null`
  /// yapar.
  ClubInfoModel copyWith({
    String? logoPath,
    bool clearLogoPath = false,
    int? memberCount,
    int? activeMemberCount,
    int? projectCount,
    bool? isApplicationOpen,
    DateTime? updatedAt,
    String? contactEmail,
    bool clearContactEmail = false,
    String? instagramUrl,
    bool clearInstagramUrl = false,
    String? whatsappUrl,
    bool clearWhatsappUrl = false,
    String? youtubeUrl,
    bool clearYoutubeUrl = false,
    String? linkedinUrl,
    bool clearLinkedinUrl = false,
    String? nsosyalUrl,
    bool clearNsosyalUrl = false,
  }) => ClubInfoModel(
    logoPath: clearLogoPath ? null : (logoPath ?? this.logoPath),
    memberCount: memberCount ?? this.memberCount,
    activeMemberCount: activeMemberCount ?? this.activeMemberCount,
    projectCount: projectCount ?? this.projectCount,
    isApplicationOpen: isApplicationOpen ?? this.isApplicationOpen,
    updatedAt: updatedAt ?? this.updatedAt,
    contactEmail: clearContactEmail
        ? null
        : (contactEmail ?? this.contactEmail),
    instagramUrl: clearInstagramUrl
        ? null
        : (instagramUrl ?? this.instagramUrl),
    whatsappUrl: clearWhatsappUrl ? null : (whatsappUrl ?? this.whatsappUrl),
    youtubeUrl: clearYoutubeUrl ? null : (youtubeUrl ?? this.youtubeUrl),
    linkedinUrl: clearLinkedinUrl ? null : (linkedinUrl ?? this.linkedinUrl),
    nsosyalUrl: clearNsosyalUrl ? null : (nsosyalUrl ?? this.nsosyalUrl),
  );

  @override
  List<Object?> get props => [
    logoPath,
    memberCount,
    activeMemberCount,
    projectCount,
    isApplicationOpen,
    updatedAt,
    contactEmail,
    instagramUrl,
    whatsappUrl,
    youtubeUrl,
    linkedinUrl,
    nsosyalUrl,
  ];
}
