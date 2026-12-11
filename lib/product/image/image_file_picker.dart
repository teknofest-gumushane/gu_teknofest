import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/core/error/app_logger.dart';
import 'package:image_picker/image_picker.dart';

/// Seçilen bir görsel dosyası: gösterim adı ve baytlar.
final class PickedImage extends Equatable {
  /// Seçilen dosyayı oluşturur.
  const PickedImage({required this.name, required this.bytes});

  /// Dosya adı; yalnız gösterim içindir, yükleme yolunda kullanılmaz.
  final String name;

  /// Dosyanın baytları; okunamadıysa boş.
  final Uint8List bytes;

  @override
  List<Object?> get props => [name, bytes];
}

/// Görsel dosyası seçici (D-15). Testte el yazımı fake ile değiştirilir.
abstract interface class ImageFilePicker {
  /// Tek görsel seçtirir; kullanıcı vazgeçerse `null`.
  ///
  /// Fırlatmaz: seçim ya da okuma hatasında boş baytlı [PickedImage] döner.
  Future<PickedImage?> pickImage();

  /// En çok [limit] görsel seçtirir; kullanıcı vazgeçerse boş liste.
  ///
  /// Fırlatmaz: okunamayan dosya boş baytlı [PickedImage] olur.
  Future<List<PickedImage>> pickImages({required int limit});
}

/// [ImageFilePicker]'ın `image_picker` uygulaması.
final class ImagePickerFilePicker implements ImageFilePicker {
  /// Seçiciyi oluşturur; [picker] verilmezse `ImagePicker()`.
  ImagePickerFilePicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedImage?> pickImage() async {
    final XFile? file;
    try {
      file = await _picker.pickImage(source: ImageSource.gallery);
    } on Object catch (error, stackTrace) {
      AppLogger.warn(
        'Görsel seçilemedi.',
        error: error,
        stackTrace: stackTrace,
      );
      return PickedImage(name: '', bytes: Uint8List(0));
    }
    if (file == null) return null;
    return _read(file);
  }

  @override
  Future<List<PickedImage>> pickImages({required int limit}) async {
    // `image_picker` 1'den küçük sınırı `ArgumentError` ile reddeder.
    if (limit < 1) return const [];
    final List<XFile> files;
    try {
      files = await _picker.pickMultiImage(limit: limit);
    } on Object catch (error, stackTrace) {
      AppLogger.warn(
        'Görseller seçilemedi.',
        error: error,
        stackTrace: stackTrace,
      );
      return [PickedImage(name: '', bytes: Uint8List(0))];
    }
    return [for (final file in files.take(limit)) await _read(file)];
  }

  Future<PickedImage> _read(XFile file) async {
    try {
      return PickedImage(name: file.name, bytes: await file.readAsBytes());
    } on Object catch (error, stackTrace) {
      AppLogger.warn(
        'Seçilen görsel okunamadı.',
        error: error,
        stackTrace: stackTrace,
      );
      return PickedImage(name: file.name, bytes: Uint8List(0));
    }
  }
}
