import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/product/image/image_file_picker.dart';
import 'package:tf_data/tf_data.dart';

/// View model'lerin bağımlılıklara eriştiği yer. View ve widget dosyalarında
/// `GetIt` kullanılmaz (`tool/check_hardcode.sh` HC13).
mixin ProjectDependencyMixin {
  /// Uygulama saati (testte sabitlenebilir).
  AppClock get appClock => GetIt.I<AppClock>();

  // ── Repository'ler ───────────────────────────────────────────────────

  /// Kulüp bilgisi.
  ClubInfoRepository get clubInfoRepository => GetIt.I<ClubInfoRepository>();

  /// Projeler.
  ProjectRepository get projectRepository => GetIt.I<ProjectRepository>();

  /// Etkinlikler.
  EventRepository get eventRepository => GetIt.I<EventRepository>();

  /// Ekip üyeleri.
  MemberRepository get memberRepository => GetIt.I<MemberRepository>();

  /// Galeri.
  GalleryRepository get galleryRepository => GetIt.I<GalleryRepository>();

  /// Takıma Katıl başvuruları.
  JoinApplicationRepository get joinApplicationRepository =>
      GetIt.I<JoinApplicationRepository>();

  /// Depolama yolu → indirilebilir görsel adresi çözücüsü (`D-29`).
  ImageUrlRepository get imageUrlRepository => GetIt.I<ImageUrlRepository>();

  /// Görsel yükleme (D-46).
  ImageUploadRepository get imageUploadRepository =>
      GetIt.I<ImageUploadRepository>();

  /// Görsel dosyası seçici (image_picker, D-15).
  ImageFilePicker get imageFilePicker => GetIt.I<ImageFilePicker>();

  /// Yönetici oturum ve kimlik doğrulama repository'si.
  AuthRepository get authRepository => GetIt.I<AuthRepository>();

  /// Hatalı giriş denemesi kilidi.
  LoginThrottle get loginThrottle => GetIt.I<LoginThrottle>();
}
