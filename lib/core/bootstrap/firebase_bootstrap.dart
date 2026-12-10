import 'package:firebase_core/firebase_core.dart';
import 'package:gu_teknofest/core/env/app_environment.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:gu_teknofest/firebase_options.dart';

/// Firebase uygulamasını verilen ayarlarla başlatan işlev. Testte sahtesi
/// verilir.
typedef FirebaseAppInitializer = Future<void> Function(FirebaseOptions options);

/// Firebase'in açılıştaki tek başlatma yeri (kompozisyon kökü).
abstract final class FirebaseBootstrap {
  /// [env] için Firebase'i başlatır; başlattıysa `true` döner.
  ///
  /// - `prod`: gerçek proje, [DefaultFirebaseOptions.web] ayarlarıyla
  ///   (`flutterfire configure` üretir).
  /// - `mock`: Firebase hiç başlatılmaz.
  /// - `emulator`: emülatör bağlantısı #61'de gelir; şimdilik başlatılmaz.
  ///
  /// Başlatma hatası uygulamayı durdurmaz: hata yazılır, `false` döner ve
  /// uygulama sahte veriyle açılır. Veri, Firestore repository'leri gelene
  /// kadar (#64, #73) her ortamda sahtedir.
  static Future<bool> initialize(
    AppEnv env, {
    FirebaseAppInitializer initializeApp = _initializeApp,
  }) async {
    switch (env) {
      case AppEnv.mock:
        return false;
      case AppEnv.emulator:
        AppLogger.warn(
          'ENV=emulator: emülatör bağlantısı henüz yok (#61); '
          'Firebase başlatılmadı.',
        );
        return false;
      case AppEnv.production:
        try {
          await initializeApp(DefaultFirebaseOptions.web);
          return true;
        } on Object catch (error, stackTrace) {
          AppLogger.error(
            'Firebase başlatılamadı; sahte veriyle devam ediliyor.',
            error: error,
            stackTrace: stackTrace,
          );
          return false;
        }
    }
  }

  static Future<void> _initializeApp(FirebaseOptions options) async {
    await Firebase.initializeApp(options: options);
  }
}
