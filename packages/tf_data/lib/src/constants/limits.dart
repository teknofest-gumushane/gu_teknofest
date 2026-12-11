/// Sayısal ve süre sınırları — tek yer. Servis ve repository kodunda sınır
/// sayısı elle yazılmaz; güvenlik kuralları yazılınca aynı değerler oradaki
/// karşılıklarıyla eşleşmelidir.
abstract final class Limits {
  // ── Kimlik doğrulama (admin girişi) ──────────────────────────────────

  /// Kilitlenmeden önce izin verilen hatalı giriş sayısı (`LoginThrottle`).
  static const int loginMaxFailedAttempts = 5;

  /// Hatalı giriş kilidinin süresi (`LoginThrottle`).
  static const Duration loginLockout = Duration(seconds: 30);

  /// `AuthService` çağrılarının zaman aşımı.
  static const Duration authTimeout = Duration(seconds: 15);

  // ── Altyapı ──────────────────────────────────────────────────────────

  /// `FirestoreService` okuma / yazma zaman aşımı.
  static const Duration firestoreTimeout = Duration(seconds: 10);

  /// `StorageService.upload` zaman aşımı.
  static const Duration storageUploadTimeout = Duration(seconds: 60);

  /// `RetryPolicy` bekleme süreleri; deneme sayısı = liste uzunluğu.
  static const List<Duration> retryBackoff = [
    Duration(milliseconds: 250),
    Duration(milliseconds: 500),
    Duration(milliseconds: 1000),
  ];

  /// Tek `WriteBatch` içindeki yazma üst sınırı (Firestore 500 sınırının
  /// altında pay).
  static const int batchMaxWrites = 450;

  /// Sayfalı sorguların varsayılan sayfa boyutu.
  static const int pageSize = 20;

  /// Türkiye saati sabit UTC+3'tür (yaz saati yok).
  static const Duration istanbulUtcOffset = Duration(hours: 3);

  // ── Görseller ────────────────────────────────────────────────────────

  /// Yüklenebilen görselin en büyük boyutu, MB (arayüz metni için).
  static const int imageMaxMegabytes = 5;

  /// Yüklenebilen bir görselin en büyük boyutu (5 MB). Proje, etkinlik,
  /// galeri, üye fotoğrafı ve logo için aynıdır.
  static const int imageMaxBytes = imageMaxMegabytes * 1024 * 1024;

  /// Tek seferde seçilip yüklenebilecek en çok görsel (galeri ve etkinlik
  /// toplu yüklemesi).
  static const int imageBatchMaxCount = 10;

  // ── Başvuru formu ────────────────────────────────────────────────────

  /// Ad ve soyad alanlarının en az karakter sayısı.
  static const int nameMinLength = 2;

  /// Ad ve soyad alanlarının en fazla karakter sayısı.
  static const int nameMaxLength = 50;

  /// Sınıf alanının en fazla karakter sayısı.
  static const int classYearMaxLength = 20;

  /// Bölüm alanının en az karakter sayısı.
  static const int departmentMinLength = 2;

  /// Bölüm alanının en fazla karakter sayısı.
  static const int departmentMaxLength = 80;

  /// E-posta alanının en fazla karakter sayısı.
  static const int emailMaxLength = 254;

  /// "Kendinizden kısaca bahsedin" alanının en fazla karakter sayısı.
  static const int aboutMaxLength = 1000;

  /// KVKK aydınlatma metni sürüm dizgisinin en fazla karakter sayısı.
  static const int kvkkVersionMaxLength = 20;

  // ── Admin içerik formları (D-38) ─────────────────────────────────────

  /// Kısa metin alanlarının en fazla karakter sayısı (ad, başlık, ünvan,
  /// konum, mekân, web adresi).
  static const int shortTextMaxLength = 120;

  /// Uzun metin alanlarının (açıklamalar) en fazla karakter sayısı.
  static const int longTextMaxLength = 2000;

  /// Tek bir proje etiketinin en fazla karakter sayısı.
  static const int tagMaxLength = 30;

  /// Bir projeye eklenebilecek en fazla etiket sayısı.
  static const int tagsMaxCount = 10;

  /// Sıra (`displayOrder`) alanının üst sınırı (0 … 9999).
  static const int displayOrderMax = 9999;

  /// Kulüp istatistik sayılarının üst sınırı (0 … 100000).
  static const int statMaxValue = 100000;
}
