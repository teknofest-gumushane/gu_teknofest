import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_breakpoints.dart';

/// Yazı stilleri (`docs/token-map.md`). Ekran kodu `context.tf.text.*` ile
/// erişir. Stiller renksizdir; renk çağrı yerinde `context.tf.colors` ile
/// verilir.
@immutable
final class TfTypography {
  const TfTypography._({
    required this.headline,
    required this.title,
    required this.bodyLarge,
    required this.body,
    required this.bodySmall,
    required this.label,
    required this.eyebrow,
    required this.caption,
    required this.heroDisplay,
    required this.sectionTitle,
    required this.statNumber,
    required this.dateDisplay,
    required this.panelTitle,
    required this.featureTitle,
    required this.heroLead,
    required this.lead,
    required this.titleSmall,
    required this.bodyMedium,
    required this.labelLarge,
    required this.eyebrowNumber,
    required this.overline,
    required this.avatarInitials,
  });

  /// [width] genişliğindeki ekran için stiller (başlıklar küçük ekranda
  /// küçülür).
  factory TfTypography.forWidth(double width) {
    final device = TfBreakpoints.classOf(width);
    return TfTypography._(
      headline: device == TfDeviceClass.mobile
          ? _style(30, 38, semiBold)
          : _style(36, 44, semiBold),
      title: _style(20, 28, semiBold),
      bodyLarge: _style(18, 28, regular),
      body: _style(16, 26, regular),
      bodySmall: _style(14, 22, regular),
      label: _style(14, 20, semiBold),
      eyebrow: _style(13, 18, semiBold, letterSpacing: 2.6),
      caption: _style(12, 16, medium),
      heroDisplay: switch (device) {
        TfDeviceClass.desktop => _style(76, 79, semiBold, tracking: -0.025),
        TfDeviceClass.tablet => _style(56, 58, semiBold, tracking: -0.025),
        TfDeviceClass.mobile => _style(40, 42, semiBold, tracking: -0.025),
      },
      sectionTitle: device == TfDeviceClass.desktop
          ? _style(40, 46, semiBold, tracking: -0.02)
          : _style(30, 35, semiBold, tracking: -0.02),
      statNumber: switch (device) {
        TfDeviceClass.desktop => _style(56, 56, semiBold, tracking: -0.02),
        TfDeviceClass.tablet => _style(44, 44, semiBold, tracking: -0.02),
        TfDeviceClass.mobile => _style(36, 36, semiBold, tracking: -0.02),
      },
      dateDisplay: device == TfDeviceClass.desktop
          ? _style(72, 65, semiBold, tracking: -0.03)
          : _style(56, 50, semiBold, tracking: -0.03),
      panelTitle: device == TfDeviceClass.mobile
          ? _style(24, 29, semiBold)
          : _style(30, 36, semiBold),
      featureTitle: device == TfDeviceClass.mobile
          ? _style(22, 29, semiBold)
          : _style(26, 34, semiBold),
      heroLead: device == TfDeviceClass.desktop
          ? _style(20, 32, regular)
          : _style(17, 27, regular),
      lead: device == TfDeviceClass.desktop
          ? _style(19, 31, regular)
          : _style(17, 28, regular),
      titleSmall: _style(18, 26, semiBold),
      bodyMedium: _style(15, 24, regular),
      labelLarge: _style(15, 20, semiBold),
      eyebrowNumber: _style(13, 18, semiBold, letterSpacing: 1.04),
      overline: _style(12, 16, semiBold, letterSpacing: 1.68),
      avatarInitials: _style(26, 32, semiBold, letterSpacing: 0.52),
    );
  }

  /// Gömülü yazı tipi ailesi (D-20).
  static const String fontFamily = 'Inter';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;

  /// Bölüm başlığı.
  final TextStyle headline;

  /// Kart başlığı, marka adı.
  final TextStyle title;

  /// Giriş metni.
  final TextStyle bodyLarge;

  /// Gövde.
  final TextStyle body;

  /// İkincil metin.
  final TextStyle bodySmall;

  /// Buton, menü linki.
  final TextStyle label;

  /// Bölüm üst etiketi (büyük harfle yazılır).
  final TextStyle eyebrow;

  /// Küçük not.
  final TextStyle caption;

  /// Hero ana başlığı (uzay görünümü): 76 / 79 (tablet 56 / 58, mobil 40 / 42), sıkı harf aralığı.
  final TextStyle heroDisplay;

  /// Bölüm başlığı (uzay görünümü): 40 / 46 (mobil ve tablet 30 / 35).
  final TextStyle sectionTitle;

  /// Hero istatistik rakamı: 56 / 56 (tablet 44, mobil 36).
  final TextStyle statNumber;

  /// Öne çıkan etkinlik kartındaki gün rakamı: 72 / 65 (mobil 56 / 50).
  final TextStyle dateDisplay;

  /// Katılım paneli başlığı: 30 / 36 (mobil 24 / 29).
  final TextStyle panelTitle;

  /// Öne çıkan etkinlik başlığı: 26 / 34 (mobil 22 / 29).
  final TextStyle featureTitle;

  /// Hero alt metni: 20 / 32 (mobil ve tablet 17 / 27).
  final TextStyle heroLead;

  /// Giriş paragrafı (Hakkımızda): 19 / 31 (mobil ve tablet 17 / 28).
  final TextStyle lead;

  /// Üye adı, marka adı: 18 / 26, 600.
  final TextStyle titleSmall;

  /// Liste maddesi, kart açıklaması: 15 / 24, 400.
  final TextStyle bodyMedium;

  /// Büyük buton yazısı: 15 / 20, 600.
  final TextStyle labelLarge;

  /// Bölüm numarası ("01"): 13 / 18, 600, harf aralığı 1.04.
  final TextStyle eyebrowNumber;

  /// Küçük büyük harfli etiket (istatistik, tarih, rozet): 12 / 16, 600, harf aralığı 1.68.
  final TextStyle overline;

  /// Avatar baş harfleri: 26 / 32, 600.
  final TextStyle avatarInitials;

  static TextStyle _style(
    double size,
    double lineHeight,
    FontWeight weight, {
    double? letterSpacing,
    double? tracking,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    // [tracking] CSS `em` karşılığı: yazı boyutuyla orantılı harf aralığı.
    letterSpacing: tracking == null ? letterSpacing : tracking * size,
  );
}
