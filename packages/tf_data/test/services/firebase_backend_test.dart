import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_storage_mocks/firebase_storage_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

import '../helpers/repo_sources.dart';

final class _RecordingFirestore implements FirebaseFirestore {
  _RecordingFirestore({this.error});

  final Error? error;
  final List<(String host, int port)> emulatorCalls = [];

  @override
  void useFirestoreEmulator(
    String host,
    int port, {
    bool sslEnabled = false,
    bool automaticHostMapping = true,
  }) {
    if (error != null) throw error!;
    emulatorCalls.add((host, port));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _RecordingAuth implements FirebaseAuth {
  _RecordingAuth({this.error});

  final Error? error;
  final List<(String host, int port)> emulatorCalls = [];

  @override
  Future<void> useAuthEmulator(
    String host,
    int port, {
    bool automaticHostMapping = true,
  }) async {
    if (error != null) throw error!;
    emulatorCalls.add((host, port));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _RecordingStorage implements FirebaseStorage {
  _RecordingStorage({this.error});

  final Error? error;
  final List<(String host, int port)> emulatorCalls = [];

  @override
  Future<void> useStorageEmulator(
    String host,
    int port, {
    bool automaticHostMapping = true,
  }) async {
    if (error != null) throw error!;
    emulatorCalls.add((host, port));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('FirebaseBackend', () {
    test('fromInstances verilen SDK örneklerini servislere sarar', () {
      final backend = FirebaseBackend.fromInstances(
        firestore: FakeFirebaseFirestore(),
        auth: MockFirebaseAuth(),
        storage: MockFirebaseStorage(),
      );

      expect(backend.firestore, isA<FirebaseFirestoreService>());
      expect(backend.auth, isA<FirebaseAuthService>());
      expect(backend.storage, isA<FirebaseStorageService>());
    });

    test(
      'connect: emulator verilirse üç SDK kendi host ve portuna bağlanır',
      () async {
        final firestore = _RecordingFirestore();
        final auth = _RecordingAuth();
        final storage = _RecordingStorage();
        const config = FirebaseEmulatorConfig(
          host: '10.0.2.2',
          firestorePort: 8181,
          authPort: 9191,
          storagePort: 9292,
        );

        final backend = await FirebaseBackend.connect(
          emulator: config,
          firestore: firestore,
          auth: auth,
          storage: storage,
        );

        expect(firestore.emulatorCalls, [('10.0.2.2', 8181)]);
        expect(auth.emulatorCalls, [('10.0.2.2', 9191)]);
        expect(storage.emulatorCalls, [('10.0.2.2', 9292)]);
        expect(backend.firestore, isA<FirebaseFirestoreService>());
        expect(backend.auth, isA<FirebaseAuthService>());
        expect(backend.storage, isA<FirebaseStorageService>());
      },
    );

    test(
      'connect: emulator null ise hiçbir use*Emulator çağrısı yapılmaz',
      () async {
        final firestore = _RecordingFirestore();
        final auth = _RecordingAuth();
        final storage = _RecordingStorage();

        final backend = await FirebaseBackend.connect(
          firestore: firestore,
          auth: auth,
          storage: storage,
        );

        expect(firestore.emulatorCalls, isEmpty);
        expect(auth.emulatorCalls, isEmpty);
        expect(storage.emulatorCalls, isEmpty);
        expect(backend.firestore, isA<FirebaseFirestoreService>());
        expect(backend.auth, isA<FirebaseAuthService>());
        expect(backend.storage, isA<FirebaseStorageService>());
      },
    );

    test('connect: emülatör bağlantı hatası yutulmaz (fırlatılır)', () async {
      await expectLater(
        () => FirebaseBackend.connect(
          emulator: const FirebaseEmulatorConfig(),
          firestore: _RecordingFirestore(
            error: StateError('firestore emulator failed'),
          ),
          auth: _RecordingAuth(),
          storage: _RecordingStorage(),
        ),
        throwsStateError,
      );
      await expectLater(
        () => FirebaseBackend.connect(
          emulator: const FirebaseEmulatorConfig(),
          firestore: _RecordingFirestore(),
          auth: _RecordingAuth(error: StateError('auth emulator failed')),
          storage: _RecordingStorage(),
        ),
        throwsStateError,
      );
      await expectLater(
        () => FirebaseBackend.connect(
          emulator: const FirebaseEmulatorConfig(),
          firestore: _RecordingFirestore(),
          auth: _RecordingAuth(),
          storage: _RecordingStorage(
            error: StateError('storage emulator failed'),
          ),
        ),
        throwsStateError,
      );
    });
  });

  group('FirebaseEmulatorConfig', () {
    test(
      'varsayılan portlar firebase/firebase.json emülatör ayarlarıyla aynı',
      () {
        const config = FirebaseEmulatorConfig();
        final json = readRepoJson('firebase/firebase.json');
        final emulators = json['emulators']! as Map<String, Object?>;
        final firestore = emulators['firestore']! as Map<String, Object?>;
        final auth = emulators['auth']! as Map<String, Object?>;
        final storage = emulators['storage']! as Map<String, Object?>;

        expect(config.host, '127.0.0.1');
        expect(config.firestorePort, firestore['port']);
        expect(config.authPort, auth['port']);
        expect(config.storagePort, storage['port']);
      },
    );

    test('props tüm alanları içerir ve eşitliği belirler', () {
      const base = FirebaseEmulatorConfig();

      expect(base, const FirebaseEmulatorConfig());
      expect(base.props, [
        base.host,
        base.firestorePort,
        base.authPort,
        base.storagePort,
      ]);
      expect(base, isNot(const FirebaseEmulatorConfig(host: 'localhost')));
      expect(base, isNot(const FirebaseEmulatorConfig(firestorePort: 8081)));
      expect(base, isNot(const FirebaseEmulatorConfig(authPort: 9100)));
      expect(base, isNot(const FirebaseEmulatorConfig(storagePort: 9200)));
    });
  });
}
