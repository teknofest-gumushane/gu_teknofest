import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/core/bootstrap/firebase_bootstrap.dart';
import 'package:gu_teknofest/core/constants/firebase_constants.dart';
import 'package:gu_teknofest/core/env/app_environment.dart';
import 'package:gu_teknofest/firebase_options.dart';
import 'package:tf_data/tf_data.dart';

final class _StubFirestoreService implements FirestoreService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _StubAuthService implements AuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _StubStorageService implements StorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('FirebaseBootstrap.initialize', () {
    late List<FirebaseOptions> initCalls;
    late List<FirebaseEmulatorConfig?> connectCalls;
    late List<String> callOrder;
    late FirebaseBackend fakeBackend;

    Future<void> recordingInitializer(FirebaseOptions options) async {
      callOrder.add('initializeApp');
      initCalls.add(options);
    }

    Future<FirebaseBackend> recordingConnector({
      FirebaseEmulatorConfig? emulator,
    }) async {
      callOrder.add('connect');
      connectCalls.add(emulator);
      return fakeBackend;
    }

    setUp(() {
      initCalls = [];
      connectCalls = [];
      callOrder = [];
      fakeBackend = FirebaseBackend(
        firestore: _StubFirestoreService(),
        auth: _StubAuthService(),
        storage: _StubStorageService(),
      );
    });

    test('mock: Firebase başlatılmaz, null döner', () async {
      final backend = await FirebaseBootstrap.initialize(
        AppEnv.mock,
        initializeApp: recordingInitializer,
        connect: recordingConnector,
      );

      expect(backend, isNull);
      expect(initCalls, isEmpty);
      expect(connectCalls, isEmpty);
    });

    test(
      'emulator: emulatorOptions ile başlatılır, ardından emülatöre bağlanır',
      () async {
        final backend = await FirebaseBootstrap.initialize(
          AppEnv.emulator,
          initializeApp: recordingInitializer,
          connect: recordingConnector,
        );

        expect(backend, same(fakeBackend));
        expect(callOrder, ['initializeApp', 'connect']);
        expect(initCalls, [FirebaseBootstrap.emulatorOptions]);
        expect(initCalls.single.projectId, FirebaseConstants.emulatorProjectId);
        expect(connectCalls, [const FirebaseEmulatorConfig()]);
      },
    );

    test(
      'emulator: initializeApp hata fırlatırsa yutulmaz ve connect çağrılmaz',
      () async {
        await expectLater(
          () => FirebaseBootstrap.initialize(
            AppEnv.emulator,
            initializeApp: (_) async => throw FirebaseException(plugin: 'core'),
            connect: recordingConnector,
          ),
          throwsA(isA<FirebaseException>()),
        );
        expect(connectCalls, isEmpty);
      },
    );

    test('emulator: connect hata fırlatırsa yutulmaz', () async {
      await expectLater(
        () => FirebaseBootstrap.initialize(
          AppEnv.emulator,
          initializeApp: recordingInitializer,
          connect: ({emulator}) async => throw StateError('connect failed'),
        ),
        throwsStateError,
      );
    });

    test(
      'prod: gerçek projenin web ayarlarıyla başlar, emülatörsüz bağlanır, '
      'App Check çağırır ve backend döner',
      () async {
        final firebaserc = jsonDecode(
          File('firebase/.firebaserc').readAsStringSync(),
        ) as Map<String, Object?>;
        final projects = firebaserc['projects']! as Map<String, Object?>;
        final activatedKeys = <String>[];

        final backend = await FirebaseBootstrap.initialize(
          AppEnv.production,
          initializeApp: recordingInitializer,
          connect: recordingConnector,
          recaptchaSiteKey: 'site-key-123',
          activateAppCheckFn: (key) async {
            callOrder.add('activateAppCheck');
            activatedKeys.add(key);
          },
        );

        expect(backend, same(fakeBackend));
        expect(callOrder, ['initializeApp', 'connect', 'activateAppCheck']);
        expect(initCalls, [DefaultFirebaseOptions.web]);
        expect(initCalls.single.projectId, projects['prod']);
        expect(connectCalls, [null]);
        expect(activatedKeys, ['site-key-123']);
      },
    );

    test(
      'prod: initializeApp hata fırlatırsa yutulmaz ve connect çağrılmaz',
      () async {
        await expectLater(
          () => FirebaseBootstrap.initialize(
            AppEnv.production,
            initializeApp: (_) async => throw FirebaseException(plugin: 'core'),
            connect: recordingConnector,
          ),
          throwsA(isA<FirebaseException>()),
        );
        expect(connectCalls, isEmpty);
      },
    );

    test('prod: connect hata fırlatırsa yutulmaz', () async {
      await expectLater(
        () => FirebaseBootstrap.initialize(
          AppEnv.production,
          initializeApp: recordingInitializer,
          connect: ({emulator}) async => throw StateError('connect failed'),
        ),
        throwsStateError,
      );
    });
  });

  group('FirebaseBootstrap.activateAppCheck', () {
    test(
      'prod + dolu anahtar → activate bir kez aynı anahtarla ve true',
      () async {
        final calls = <String>[];

        final activated = await FirebaseBootstrap.activateAppCheck(
          AppEnv.production,
          siteKey: 'recaptcha-site-key',
          activate: (key) async => calls.add(key),
        );

        expect(activated, isTrue);
        expect(calls, ['recaptcha-site-key']);
      },
    );

    test('prod + boş anahtar → çağrı yok ve false', () async {
      final calls = <String>[];

      final activatedEmpty = await FirebaseBootstrap.activateAppCheck(
        AppEnv.production,
        siteKey: '',
        activate: (key) async => calls.add(key),
      );
      final activatedSpaces = await FirebaseBootstrap.activateAppCheck(
        AppEnv.production,
        siteKey: '   ',
        activate: (key) async => calls.add(key),
      );

      expect(activatedEmpty, isFalse);
      expect(activatedSpaces, isFalse);
      expect(calls, isEmpty);
    });

    test('emulator ve mock → dolu anahtarla bile çağrı yok ve false', () async {
      final calls = <String>[];

      final emulatorResult = await FirebaseBootstrap.activateAppCheck(
        AppEnv.emulator,
        siteKey: 'recaptcha-site-key',
        activate: (key) async => calls.add(key),
      );
      final mockResult = await FirebaseBootstrap.activateAppCheck(
        AppEnv.mock,
        siteKey: 'recaptcha-site-key',
        activate: (key) async => calls.add(key),
      );

      expect(emulatorResult, isFalse);
      expect(mockResult, isFalse);
      expect(calls, isEmpty);
    });
  });

  group('FirebaseBootstrap.emulatorOptions ve yapılandırma paritesi', () {
    test(
      'emulatorOptions tüm alanları FirebaseConstants sabitlerinden alır',
      () {
        final options = FirebaseBootstrap.emulatorOptions;

        expect(options.apiKey, FirebaseConstants.emulatorApiKey);
        expect(options.appId, FirebaseConstants.emulatorAppId);
        expect(options.messagingSenderId, FirebaseConstants.emulatorSenderId);
        expect(options.projectId, FirebaseConstants.emulatorProjectId);
        expect(options.storageBucket, FirebaseConstants.emulatorStorageBucket);
      },
    );

    test(
      'firebase/.firebaserc ve tool/emulators.sh proje kimliği '
      'demo- önekli emulatorProjectId ile aynı',
      () {
        final json = jsonDecode(
          File('firebase/.firebaserc').readAsStringSync(),
        ) as Map<String, Object?>;
        final projects = json['projects']! as Map<String, Object?>;
        final emulatorsScript = File('tool/emulators.sh').readAsStringSync();

        expect(FirebaseConstants.emulatorProjectId, startsWith('demo-'));
        expect(projects['default'], FirebaseConstants.emulatorProjectId);
        expect(
          emulatorsScript,
          contains('PROJECT_ID="${FirebaseConstants.emulatorProjectId}"'),
        );
      },
    );

    test(
      'firebase/firebase.json hub portu, FirebaseEmulatorConfig.host ve '
      'tool/dev.sh emulatorHubUrl ile aynı',
      () {
        final json = jsonDecode(
          File('firebase/firebase.json').readAsStringSync(),
        ) as Map<String, Object?>;
        final emulators = json['emulators']! as Map<String, Object?>;
        final hub = emulators['hub']! as Map<String, Object?>;
        final hubUri = Uri.parse(FirebaseConstants.emulatorHubUrl);
        final devScript = File('tool/dev.sh').readAsStringSync();

        expect(hubUri.host, const FirebaseEmulatorConfig().host);
        expect(hubUri.port, hub['port']);
        expect(devScript, contains(FirebaseConstants.emulatorHubUrl));
      },
    );
  });
}
