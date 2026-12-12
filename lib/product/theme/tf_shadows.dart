import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';

/// Gölgeler ve ışımalar (`docs/token-map.md`).
abstract final class TfShadows {
  static const Color _primary95 = Color(0xF21D3FD1);
  static const Color _primary90 = Color(0xE61D3FD1);
  static const Color _primary85 = Color(0xD91D3FD1);
  static const Color _primary80 = Color(0xCC1D3FD1);
  static const Color _primary60 = Color(0x991D3FD1);
  static const Color _accent90 = Color(0xE6E93820);
  static const Color _deep90 = Color(0xE60E137A);
  static const Color _deep70 = Color(0xB30E137A);
  static const Color _deep60 = Color(0x990E137A);
  static const Color _deep40 = Color(0x660E137A);
  static const Color _primaryGlow65 = Color(0xA61D3FD1);
  static const Color _white6 = Color(0x0FFFFFFF);
  static const Color _white3 = Color(0x08FFFFFF);

  /// Kart gölgesi; açık zemindeki kartın üzerine gelme gölgesi.
  static final List<BoxShadow> soft = [
    BoxShadow(
      color: TfColors.light.shadow,
      offset: const Offset(0, 20),
      blurRadius: 45,
      spreadRadius: -20,
    ),
  ];

  /// Yapışkan üst barın altındaki gölge.
  static final List<BoxShadow> header = [
    BoxShadow(
      color: TfColors.light.shadow,
      offset: const Offset(0, 4),
      blurRadius: 16,
      spreadRadius: -8,
    ),
  ];

  /// Birincil butonun mavi ışıması (`0 12 32 -14`, primary %95).
  static const List<BoxShadow> buttonPrimary = [
    BoxShadow(
      color: _primary95,
      offset: Offset(0, 12),
      blurRadius: 32,
      spreadRadius: -14,
    ),
  ];

  /// Birincil butonun üzerine gelince kırmızı ışıması (accent %90).
  static const List<BoxShadow> buttonAccent = [
    BoxShadow(
      color: _accent90,
      offset: Offset(0, 12),
      blurRadius: 32,
      spreadRadius: -14,
    ),
  ];

  /// Koyu banttaki kartın üzerine gelince mavi ışıması (proje kartı).
  static const List<BoxShadow> bandCardHover = [
    BoxShadow(color: _primary60, spreadRadius: 1),
    BoxShadow(
      color: _primary80,
      offset: Offset(0, 24),
      blurRadius: 60,
      spreadRadius: -24,
    ),
  ];

  /// Galeri karosunun üzerine gelince / odakta ışıması.
  static const List<BoxShadow> tileHover = [
    BoxShadow(color: _primary95, spreadRadius: 1),
    BoxShadow(
      color: _primary85,
      offset: Offset(0, 20),
      blurRadius: 50,
      spreadRadius: -20,
    ),
  ];

  /// Zaman çizelgesi kartının üzerine gelince ışıması.
  static const List<BoxShadow> timelineHover = [
    BoxShadow(
      color: _primary90,
      offset: Offset(0, 20),
      blurRadius: 50,
      spreadRadius: -30,
    ),
  ];

  /// Sosyal medya karosunun üzerine gelince ışıması.
  static const List<BoxShadow> socialTileHover = [
    BoxShadow(
      color: _primary95,
      offset: Offset(0, 16),
      blurRadius: 40,
      spreadRadius: -14,
    ),
  ];

  /// Öne çıkan etkinlik kartının gölgesi.
  static const List<BoxShadow> featureCard = [
    BoxShadow(
      color: _primary95,
      offset: Offset(0, 40),
      blurRadius: 80,
      spreadRadius: -40,
    ),
  ];

  /// Hakkımızda onay listesi kartının gölgesi.
  static const List<BoxShadow> listCard = [
    BoxShadow(
      color: _deep60,
      offset: Offset(0, 30),
      blurRadius: 60,
      spreadRadius: -30,
    ),
  ];

  /// Ekibe katılım panelinin gölgesi.
  static const List<BoxShadow> joinPanel = [
    BoxShadow(
      color: _deep70,
      offset: Offset(0, 30),
      blurRadius: 60,
      spreadRadius: -30,
    ),
  ];

  /// Üye kartının üzerine gelince gölgesi.
  static const List<BoxShadow> memberCardHover = [
    BoxShadow(
      color: _deep40,
      offset: Offset(0, 20),
      blurRadius: 45,
      spreadRadius: -20,
    ),
  ];

  /// Adım kartı ikon karosunun ışıması.
  static const List<BoxShadow> stepIcon = [
    BoxShadow(
      color: _primary85,
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -10,
    ),
  ];

  /// Üye avatarının gölgesi.
  static const List<BoxShadow> avatar = [
    BoxShadow(
      color: _deep60,
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -10,
    ),
  ];

  /// Hero yörüngesindeki beyaz logo dairesinin halkaları ve ışıması.
  static const List<BoxShadow> orbitCore = [
    BoxShadow(color: _white6, spreadRadius: 10),
    BoxShadow(color: _white3, spreadRadius: 22),
    BoxShadow(
      color: _deep90,
      offset: Offset(0, 30),
      blurRadius: 80,
      spreadRadius: -10,
    ),
    BoxShadow(color: _primaryGlow65, blurRadius: 110),
  ];

  /// Bir noktanın çevresindeki düz hale (CSS `0 0 0 4px renk`). [color]
  /// genelde `context.tf.colors.accentHalo / primaryHalo / successHalo`.
  static List<BoxShadow> halo(Color color) => [
    BoxShadow(color: color, spreadRadius: TfSizes.haloWidth),
  ];
}
