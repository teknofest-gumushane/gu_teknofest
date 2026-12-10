import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:meta/meta.dart';
import 'package:tf_data/src/services/auth_service.dart';
import 'package:tf_data/src/services/firestore_service.dart';
import 'package:tf_data/src/services/storage_service.dart';

/// Yerel emülatör adresleri. Varsayılanlar `firebase/firebase.json` ile
/// aynıdır (test eşitler).
final class FirebaseEmulatorConfig extends Equatable {
  /// Emülatör adres ve portlarını tanımlar.
  const FirebaseEmulatorConfig({
    this.host = '127.0.0.1',
    this.firestorePort = 8080,
    this.authPort = 9099,
    this.storagePort = 9199,
  });

  /// Emülatör ana makine adresi.
  final String host;

  /// Firestore emülatör portu.
  final int firestorePort;

  /// Auth emülatör portu.
  final int authPort;

  /// Storage emülatör portu.
  final int storagePort;

  @override
  List<Object?> get props => [host, firestorePort, authPort, storagePort];
}

/// Firebase servislerinin tek kurulum yeri. Uygulama SDK tiplerini görmez;
/// yalnızca servis arayüzlerini alır.
final class FirebaseBackend {
  /// Hazır servislerle kurar (kök testlerde el yazımı fake servislerle).
  const FirebaseBackend({
    required this.firestore,
    required this.auth,
    required this.storage,
  });

  /// Verilen SDK örneklerini servislere sarar (`tf_data` testlerinde fake SDK
  /// örnekleriyle).
  factory FirebaseBackend.fromInstances({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required FirebaseStorage storage,
  }) => FirebaseBackend(
    firestore: FirebaseFirestoreService(firestore),
    auth: FirebaseAuthService(auth),
    storage: FirebaseStorageService(storage),
  );

  /// Firestore servis arayüzü (`FirebaseFirestoreService`).
  final FirestoreService firestore;

  /// Kimlik doğrulama servis arayüzü (`FirebaseAuthService`).
  final AuthService auth;

  /// Dosya depolama servis arayüzü (`FirebaseStorageService`).
  final StorageService storage;

  /// Varsayılan Firebase uygulamasının servisleri. [emulator] verilirse üç SDK
  /// ilk kullanımdan önce emülatöre bağlanır. `Firebase.initializeApp`
  /// çağrıldıktan sonra çağrılır.
  ///
  /// [firestore], [auth] ve [storage] yalnızca birim testlerde sahte SDK
  /// örneği geçmek içindir.
  static Future<FirebaseBackend> connect({
    FirebaseEmulatorConfig? emulator,
    @visibleForTesting FirebaseFirestore? firestore,
    @visibleForTesting FirebaseAuth? auth,
    @visibleForTesting FirebaseStorage? storage,
  }) async {
    final db = firestore ?? FirebaseFirestore.instance;
    final authSdk = auth ?? FirebaseAuth.instance;
    final storageSdk = storage ?? FirebaseStorage.instance;
    if (emulator != null) {
      db.useFirestoreEmulator(emulator.host, emulator.firestorePort);
      await authSdk.useAuthEmulator(emulator.host, emulator.authPort);
      await storageSdk.useStorageEmulator(emulator.host, emulator.storagePort);
    }
    return FirebaseBackend.fromInstances(
      firestore: db,
      auth: authSdk,
      storage: storageSdk,
    );
  }
}
