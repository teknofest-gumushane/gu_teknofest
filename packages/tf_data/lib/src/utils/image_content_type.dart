import 'dart:typed_data';

/// Görselin içerik türünü baytların imzasından belirler (D-46).
///
/// Dosya adı ve tarayıcının bildirdiği tür kullanılmaz; yalnızca yüklenebilen
/// üç tür (`StoragePaths.extensionByContentType`) tanınır.
abstract final class ImageContentType {
  /// JPEG içerik türü (imza `FF D8 FF`).
  static const String jpeg = 'image/jpeg';

  /// PNG içerik türü (imza `89 50 4E 47 0D 0A 1A 0A`).
  static const String png = 'image/png';

  /// WebP içerik türü (imza `RIFF` + 4 bayt + `WEBP`).
  static const String webp = 'image/webp';

  /// [bytes] imzasına göre 'image/jpeg' (FF D8 FF), 'image/png'
  /// (89 50 4E 47 0D 0A 1A 0A) ya da 'image/webp' ('RIFF' + 4 bayt + 'WEBP');
  /// tanınmazsa null.
  static String? detect(Uint8List bytes) {
    if (_startsWith(bytes, _jpegSignature)) return jpeg;
    if (_startsWith(bytes, _pngSignature)) return png;
    if (_startsWith(bytes, _riffSignature) &&
        _startsWith(bytes, _webpSignature, offset: _webpOffset)) {
      return webp;
    }
    return null;
  }

  static bool _startsWith(
    Uint8List bytes,
    List<int> signature, {
    int offset = 0,
  }) {
    if (bytes.length < offset + signature.length) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[offset + i] != signature[i]) return false;
    }
    return true;
  }

  static const List<int> _jpegSignature = [0xFF, 0xD8, 0xFF];
  static const List<int> _pngSignature = [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  ];

  /// `RIFF`.
  static const List<int> _riffSignature = [0x52, 0x49, 0x46, 0x46];

  /// `WEBP`; `RIFF` ve 4 baytlık boyut alanından sonra gelir.
  static const List<int> _webpSignature = [0x57, 0x45, 0x42, 0x50];
  static const int _webpOffset = 8;
}
