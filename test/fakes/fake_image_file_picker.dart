import 'dart:async';
import 'dart:typed_data';

import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/product/image/image_file_picker.dart';

/// [ImageFilePicker] için el yazımı test fake'i.
final class FakeImageFilePicker implements ImageFilePicker {
  /// [image] tek seçimde, [images] çoklu seçimde döner; [image] `null` ise
  /// kullanıcı vazgeçmiş sayılır.
  FakeImageFilePicker({this.image, this.images = const []});

  /// Bir sonraki [pickImage] çağrısının döneceği dosya; `null` = vazgeçme.
  PickedImage? image;

  /// Bir sonraki [pickImages] çağrısının döneceği dosyalar (en çok `limit`
  /// tanesi); boş = vazgeçme.
  List<PickedImage> images;

  /// Verilirse bir sonraki seçim (tek ya da çoklu) bu tamamlayıcıyı bekler ve
  /// ardından temizlenir (seçici açıkkenki durumu denemek için).
  Completer<void>? pending;

  /// [pickImage] ve [pickImages] çağrı sayısı (toplam).
  int pickCount = 0;

  /// Son [pickImages] çağrısının sınırı.
  int? lastLimit;

  @override
  Future<PickedImage?> pickImage() async {
    pickCount++;
    await _waitPending();
    return image;
  }

  @override
  Future<List<PickedImage>> pickImages({required int limit}) async {
    pickCount++;
    lastLimit = limit;
    await _waitPending();
    return images.take(limit).toList();
  }

  Future<void> _waitPending() async {
    final completer = pending;
    if (completer == null) return;
    pending = null;
    await completer.future;
  }
}

/// GetIt'teki [ImageFilePicker] kaydını [picker] ile değiştirir.
Future<void> registerFakeImageFilePicker(FakeImageFilePicker picker) async {
  if (GetIt.I.isRegistered<ImageFilePicker>()) {
    await GetIt.I.unregister<ImageFilePicker>();
  }
  GetIt.I.registerSingleton<ImageFilePicker>(picker);
}

/// PNG imzalı, [length] baytlık örnek dosya.
PickedImage samplePng({String name = 'ornek.png', int length = 64}) => _sample(
  name,
  const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
  length,
);

/// JPEG imzalı, [length] baytlık örnek dosya.
PickedImage sampleJpeg({String name = 'ornek.jpg', int length = 64}) =>
    _sample(name, const [0xFF, 0xD8, 0xFF], length);

/// GIF imzalı (yüklenemeyen tür), [length] baytlık örnek dosya.
PickedImage sampleGif({String name = 'ornek.gif', int length = 64}) =>
    _sample(name, const [0x47, 0x49, 0x46, 0x38, 0x39, 0x61], length);

PickedImage _sample(String name, List<int> signature, int length) {
  final bytes = Uint8List(length < signature.length ? signature.length : length)
    ..setAll(0, signature);
  return PickedImage(name: name, bytes: bytes);
}
