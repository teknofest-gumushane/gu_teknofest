import 'package:tf_data/src/core/firebase_result.dart';

/// Depolama yollarını indirilebilir görsel adresine çevirir (`D-29`).
// DI ve mock/Firebase ayrımı için arayüz sözleşmesi (#6).
// ignore: one_member_abstracts
abstract interface class ImageUrlRepository {
  /// [path] depolama yolunun indirilebilir adresi; görsel gösterilemiyorsa
  /// başarı + `null`.
  Future<StorageResult<String?>> resolveUrl(String path);
}
