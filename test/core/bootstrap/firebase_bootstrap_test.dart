import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/core/bootstrap/firebase_bootstrap.dart';
import 'package:gu_teknofest/core/env/app_environment.dart';
import 'package:gu_teknofest/firebase_options.dart';

void main() {
  group('FirebaseBootstrap.initialize', () {
    late List<FirebaseOptions> calls;

    Future<void> recordingInitializer(FirebaseOptions options) async {
      calls.add(options);
    }

    setUp(() => calls = []);

    test('mock: Firebase başlatılmaz', () async {
      final started = await FirebaseBootstrap.initialize(
        AppEnv.mock,
        initializeApp: recordingInitializer,
      );

      expect(started, isFalse);
      expect(calls, isEmpty);
    });

    test('emulator: emülatör bağlantısı gelene kadar başlatılmaz', () async {
      final started = await FirebaseBootstrap.initialize(
        AppEnv.emulator,
        initializeApp: recordingInitializer,
      );

      expect(started, isFalse);
      expect(calls, isEmpty);
    });

    test('prod: gerçek projenin web ayarlarıyla bir kez başlatılır', () async {
      final started = await FirebaseBootstrap.initialize(
        AppEnv.production,
        initializeApp: recordingInitializer,
      );

      expect(started, isTrue);
      expect(calls, [DefaultFirebaseOptions.web]);
      expect(calls.single.projectId, 'gu-teknofest');
    });

    test('prod: başlatma hatası uygulamayı durdurmaz, false döner', () async {
      final started = await FirebaseBootstrap.initialize(
        AppEnv.production,
        initializeApp: (_) async => throw FirebaseException(plugin: 'core'),
      );

      expect(started, isFalse);
    });
  });
}
