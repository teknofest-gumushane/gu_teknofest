import 'package:firebase_core/firebase_core.dart';
import 'package:gu_teknofest/core/constants/firebase_constants.dart';
import 'package:gu_teknofest/core/env/app_environment.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:gu_teknofest/firebase_options.dart';
import 'package:tf_data/tf_data.dart';

/// Firebase uygulamasını verilen ayarlarla başlatan işlev. Testte sahtesi
/// verilir.
typedef FirebaseAppInitializer = Future<void> Function(FirebaseOptions options);

/// Başlatılmış Firebase uygulaması için servisleri kuran işlev. Testte sahtesi
/// verilir.
typedef FirebaseBackendConnector = Future<FirebaseBackend> Function({
  FirebaseEmulatorConfig? emulator,
});

/// Firebase'in açılıştaki tek başlatma yeri (kompozisyon kökü).
abstract final class FirebaseBootstrap {
  /// Emülatör için sahte uygulama ayarları ([FirebaseConstants]'tan).
  static FirebaseOptions get emulatorOptions => const FirebaseOptions(
    apiKey: FirebaseConstants.emulatorApiKey,
    appId: FirebaseConstants.emulatorAppId,
    messagingSenderId: FirebaseConstants.emulatorSenderId,
    projectId: FirebaseConstants.emulatorProjectId,
    storageBucket: FirebaseConstants.emulatorStorageBucket,
  );

  /// [env] için Firebase'i başlatır.
  ///
  /// - `mock`: Firebase hiç başlatılmaz; `null` döner.
  /// - `emulator`: [emulatorOptions] ile başlatır ve üç servisi yerel
  ///   emülatöre bağlayıp [FirebaseBackend] döner. Başlatma ya da bağlantı
  ///   hatası yutulmaz; `AppErrorHandler`'a ulaşır (sessiz geri dönüş yok).
  /// - `prod`: gerçek proje, [DefaultFirebaseOptions.web] ayarlarıyla başlar
  ///   (D-37) ve şimdilik `null` döner (`connect` #73 / #76'da). Başlatma
  ///   hatası uygulamayı durdurmaz: hata yazılır, `null` döner ve uygulama
  ///   sahte veriyle açılır.
  ///
  /// Veri, Firestore repository'leri gelene kadar (#64, #73) her ortamda
  /// sahtedir. Parametreler testte sahte işlev vermek içindir.
  static Future<FirebaseBackend?> initialize(
    AppEnv env, {
    FirebaseAppInitializer initializeApp = _initializeApp,
    FirebaseBackendConnector connect = FirebaseBackend.connect,
  }) async {
    switch (env) {
      case AppEnv.mock:
        return null;
      case AppEnv.emulator:
        await initializeApp(emulatorOptions);
        return connect(emulator: const FirebaseEmulatorConfig());
      case AppEnv.production:
        try {
          await initializeApp(DefaultFirebaseOptions.web);
          return null;
        } on Object catch (error, stackTrace) {
          AppLogger.error(
            'Firebase başlatılamadı; sahte veriyle devam ediliyor.',
            error: error,
            stackTrace: stackTrace,
          );
          return null;
        }
    }
  }

  static Future<void> _initializeApp(FirebaseOptions options) async {
    await Firebase.initializeApp(options: options);
  }
}
