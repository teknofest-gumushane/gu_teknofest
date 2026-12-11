import 'package:tf_data/tf_data.dart';

/// DI testleri için [FirestoreService] sahtesi; hiçbir metot çağrılmaz.
final class FakeFirestoreService implements FirestoreService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    'FakeFirestoreService.${invocation.memberName}',
  );
}

/// DI testleri için [AuthService] sahtesi; hiçbir metot çağrılmaz.
final class FakeAuthService implements AuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('FakeAuthService.${invocation.memberName}');
}

/// DI testleri için [StorageService] sahtesi; hiçbir metot çağrılmaz.
final class FakeStorageService implements StorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('FakeStorageService.${invocation.memberName}');
}
