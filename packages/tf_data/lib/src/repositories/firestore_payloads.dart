import 'package:tf_data/src/constants/firestore_fields.dart';
import 'package:tf_data/src/core/base_fields.dart';
import 'package:tf_data/src/services/firestore_types.dart';

/// Model JSON'unu Firestore yazma yüküne çevirir; kuralların (#66) beklediği
/// ortak alan düzeni tek yerde durur.
abstract final class FirestorePayloads {
  static const Set<String> _baseKeys = {
    FirestoreFields.createdAt,
    FirestoreFields.updatedAt,
    FirestoreFields.createdBy,
    FirestoreFields.isDeleted,
    FirestoreFields.deletedAt,
    FirestoreFields.deletedBy,
  };

  /// Oluşturma yükü: [modelJson] içinden ortak alanlar (`createdAt`,
  /// `updatedAt`, `createdBy`, `isDeleted`, `deletedAt`, `deletedBy`) atılır,
  /// yerine [BaseFieldsPayload.create] eklenir.
  static Json create(Json modelJson, {String? createdBy}) => {
    ..._stripBaseFields(modelJson),
    ...BaseFieldsPayload.create(createdBy: createdBy),
  };

  /// Güncelleme yükü: [modelJson] içinden ortak alanlar atılır; [clearable]
  /// içindeki anahtarlar yükte yoksa açıkça `null` yazılır. `updatedAt`
  /// eklenmez (`FirestoreService.update` ekler).
  static Json update(Json modelJson, {Set<String> clearable = const {}}) {
    final payload = _stripBaseFields(modelJson);
    for (final key in clearable) {
      if (!payload.containsKey(key)) {
        payload[key] = null;
      }
    }
    return payload;
  }

  static Json _stripBaseFields(Json modelJson) => {
    for (final entry in modelJson.entries)
      if (!_baseKeys.contains(entry.key)) entry.key: entry.value,
  };
}
