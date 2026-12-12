import 'package:material_ui/material_ui.dart';

/// Renk token'ları (`docs/token-map.md`). Ekran kodu `context.tf.colors.*` ile
/// erişir; renk değeri yalnızca bu dosyada yazılır.
@immutable
final class TfColors extends ThemeExtension<TfColors> {
  /// Renk kümesi oluşturur.
  const TfColors({
    required this.brandDark,
    required this.primary,
    required this.deep,
    required this.accent,
    required this.surface,
    required this.card,
    required this.text,
    required this.textMuted,
    required this.textSubtle,
    required this.onBrand,
    required this.onBrandMuted,
    required this.headerBackground,
    required this.border,
    required this.divider,
    required this.glass,
    required this.glassBorder,
    required this.scrim,
    required this.shadow,
    required this.danger,
    required this.success,
    required this.onBrandSubtle,
    required this.bandCard,
    required this.bandFill,
    required this.bandHover,
    required this.bandLine,
    required this.bandLineStrong,
    required this.bandLineHover,
    required this.bandDeep,
    required this.borderLight,
    required this.borderLightHover,
    required this.primaryTint,
    required this.primaryLine,
    required this.primaryLineStrong,
    required this.primaryHalo,
    required this.accentHalo,
    required this.successHalo,
  });

  /// Hero gradyanının bitişindeki parlak mavi (yalnız gradyanda kullanılır).
  static const Color heroGlow = Color(0xFF0721AC);

  /// Açık tema renkleri (şimdilik tek tema).
  static const TfColors light = TfColors(
    brandDark: Color(0xFF0A0E2E),
    primary: Color(0xFF1D3FD1),
    deep: Color(0xFF0E137A),
    accent: Color(0xFFE93820),
    surface: Color(0xFFEEF6FA),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF0A0F2C),
    textMuted: Color(0xB30E137A),
    textSubtle: Color(0x990E137A),
    onBrand: Color(0xFFFFFFFF),
    onBrandMuted: Color(0xCCFFFFFF),
    headerBackground: Color(0xF20A0E2E),
    border: Color(0x331D3FD1),
    divider: Color(0xFFDCE7F0),
    glass: Color(0x1AFFFFFF),
    glassBorder: Color(0x4DFFFFFF),
    scrim: Color(0xCC090A18),
    shadow: Color(0x590E137A),
    danger: Color(0xFFDC2626),
    success: Color(0xFF16A34A),
    onBrandSubtle: Color(0xA3FFFFFF),
    bandCard: Color(0x0AFFFFFF),
    bandFill: Color(0x0FFFFFFF),
    bandHover: Color(0x14FFFFFF),
    bandLine: Color(0x1FFFFFFF),
    bandLineStrong: Color(0x3DFFFFFF),
    bandLineHover: Color(0x80FFFFFF),
    bandDeep: Color(0xFF0C1050),
    borderLight: Color(0x291D3FD1),
    borderLightHover: Color(0x731D3FD1),
    primaryTint: Color(0x0F1D3FD1),
    primaryLine: Color(0x4D1D3FD1),
    primaryLineStrong: Color(0xB31D3FD1),
    primaryHalo: Color(0x401D3FD1),
    accentHalo: Color(0x33E93820),
    successHalo: Color(0x3816A34A),
  );

  /// Üst bar, alt bilgi, gradyan başlangıcı.
  final Color brandDark;

  /// Butonlar, linkler, etiketler, odak çerçevesi.
  final Color primary;

  /// Başlıklar, koyu metin, gradyan bitişi.
  final Color deep;

  /// Bölüm üst etiketleri, üzerine gelme, rozetler.
  final Color accent;

  /// Sayfa arka planı.
  final Color surface;

  /// Kartlar, pencereler, çekmece.
  final Color card;

  /// Gövde metni.
  final Color text;

  /// İkincil metin (`deep` %70).
  final Color textMuted;

  /// Açıklama, ipucu (`deep` %60).
  final Color textSubtle;

  /// Koyu zemin / gradyan üstündeki metin.
  final Color onBrand;

  /// Koyu zemin üstünde ikincil metin, menü linkleri (%80).
  final Color onBrandMuted;

  /// Yapışkan üst bar (`brandDark` %95).
  final Color headerBackground;

  /// Kart ve alan kenarlıkları (`primary` %20).
  final Color border;

  /// Ayırıcı çizgiler.
  final Color divider;

  /// Koyu zemin üstündeki yarı saydam yüzeyler (%10).
  final Color glass;

  /// Bunların kenarlığı (%30).
  final Color glassBorder;

  /// Pencere ve çekmece arkası karartma (%80).
  final Color scrim;

  /// Yumuşak gölge rengi (%35).
  final Color shadow;

  /// Hata durumu.
  final Color danger;

  /// Başarı durumu.
  final Color success;

  /// Koyu zemin üstünde soluk metin: istatistik etiketi, ipucu (`onBrand` %64).
  final Color onBrandSubtle;

  /// Koyu bant üstündeki kart zemini (`onBrand` %4).
  final Color bandCard;

  /// Koyu bantta hap, arama kutusu ve sosyal karo zemini (`onBrand` %6).
  final Color bandFill;

  /// Koyu bantta üzerine gelme zemini, rozet zemini (`onBrand` %8).
  final Color bandHover;

  /// Koyu bantta ince çizgi ve kart kenarlığı (`onBrand` %12).
  final Color bandLine;

  /// Koyu bantta belirgin kenarlık: hayalet buton, çip (`onBrand` %24).
  final Color bandLineStrong;

  /// Koyu bantta üzerine gelince kenarlık (`onBrand` %50).
  final Color bandLineHover;

  /// Deep tonlu koyu bant zemini (`deep` %45, `brandDark` üstünde).
  final Color bandDeep;

  /// Açık zemindeki kart kenarlığı (`primary` %16).
  final Color borderLight;

  /// Açık zemindeki kartın üzerine gelince kenarlığı (`primary` %45).
  final Color borderLightHover;

  /// Açık zeminde çerçeveli butonun üzerine gelme zemini (`primary` %6).
  final Color primaryTint;

  /// Açık zeminde çerçeve; koyu bantta etiket zemini (`primary` %30).
  final Color primaryLine;

  /// Koyu bantta etiket kenarlığı, arama odak halkası (`primary` %70).
  final Color primaryLineStrong;

  /// Birincil nokta / ikon çevresindeki hale (`primary` %25).
  final Color primaryHalo;

  /// Kırmızı nokta çevresindeki hale (`accent` %20).
  final Color accentHalo;

  /// Yeşil durum noktası çevresindeki hale (`success` %22).
  final Color successHalo;

  @override
  TfColors copyWith({
    Color? brandDark,
    Color? primary,
    Color? deep,
    Color? accent,
    Color? surface,
    Color? card,
    Color? text,
    Color? textMuted,
    Color? textSubtle,
    Color? onBrand,
    Color? onBrandMuted,
    Color? headerBackground,
    Color? border,
    Color? divider,
    Color? glass,
    Color? glassBorder,
    Color? scrim,
    Color? shadow,
    Color? danger,
    Color? success,
    Color? onBrandSubtle,
    Color? bandCard,
    Color? bandFill,
    Color? bandHover,
    Color? bandLine,
    Color? bandLineStrong,
    Color? bandLineHover,
    Color? bandDeep,
    Color? borderLight,
    Color? borderLightHover,
    Color? primaryTint,
    Color? primaryLine,
    Color? primaryLineStrong,
    Color? primaryHalo,
    Color? accentHalo,
    Color? successHalo,
  }) => TfColors(
    brandDark: brandDark ?? this.brandDark,
    primary: primary ?? this.primary,
    deep: deep ?? this.deep,
    accent: accent ?? this.accent,
    surface: surface ?? this.surface,
    card: card ?? this.card,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textSubtle: textSubtle ?? this.textSubtle,
    onBrand: onBrand ?? this.onBrand,
    onBrandMuted: onBrandMuted ?? this.onBrandMuted,
    headerBackground: headerBackground ?? this.headerBackground,
    border: border ?? this.border,
    divider: divider ?? this.divider,
    glass: glass ?? this.glass,
    glassBorder: glassBorder ?? this.glassBorder,
    scrim: scrim ?? this.scrim,
    shadow: shadow ?? this.shadow,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    onBrandSubtle: onBrandSubtle ?? this.onBrandSubtle,
    bandCard: bandCard ?? this.bandCard,
    bandFill: bandFill ?? this.bandFill,
    bandHover: bandHover ?? this.bandHover,
    bandLine: bandLine ?? this.bandLine,
    bandLineStrong: bandLineStrong ?? this.bandLineStrong,
    bandLineHover: bandLineHover ?? this.bandLineHover,
    bandDeep: bandDeep ?? this.bandDeep,
    borderLight: borderLight ?? this.borderLight,
    borderLightHover: borderLightHover ?? this.borderLightHover,
    primaryTint: primaryTint ?? this.primaryTint,
    primaryLine: primaryLine ?? this.primaryLine,
    primaryLineStrong: primaryLineStrong ?? this.primaryLineStrong,
    primaryHalo: primaryHalo ?? this.primaryHalo,
    accentHalo: accentHalo ?? this.accentHalo,
    successHalo: successHalo ?? this.successHalo,
  );

  @override
  TfColors lerp(TfColors? other, double t) {
    if (other == null) return this;
    return TfColors(
      brandDark: Color.lerp(brandDark, other.brandDark, t) ?? brandDark,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      deep: Color.lerp(deep, other.deep, t) ?? deep,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      card: Color.lerp(card, other.card, t) ?? card,
      text: Color.lerp(text, other.text, t) ?? text,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t) ?? textSubtle,
      onBrand: Color.lerp(onBrand, other.onBrand, t) ?? onBrand,
      onBrandMuted:
          Color.lerp(onBrandMuted, other.onBrandMuted, t) ?? onBrandMuted,
      headerBackground:
          Color.lerp(headerBackground, other.headerBackground, t) ??
          headerBackground,
      border: Color.lerp(border, other.border, t) ?? border,
      divider: Color.lerp(divider, other.divider, t) ?? divider,
      glass: Color.lerp(glass, other.glass, t) ?? glass,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t) ?? glassBorder,
      scrim: Color.lerp(scrim, other.scrim, t) ?? scrim,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      success: Color.lerp(success, other.success, t) ?? success,
      onBrandSubtle:
          Color.lerp(onBrandSubtle, other.onBrandSubtle, t) ?? onBrandSubtle,
      bandCard: Color.lerp(bandCard, other.bandCard, t) ?? bandCard,
      bandFill: Color.lerp(bandFill, other.bandFill, t) ?? bandFill,
      bandHover: Color.lerp(bandHover, other.bandHover, t) ?? bandHover,
      bandLine: Color.lerp(bandLine, other.bandLine, t) ?? bandLine,
      bandLineStrong:
          Color.lerp(bandLineStrong, other.bandLineStrong, t) ?? bandLineStrong,
      bandLineHover:
          Color.lerp(bandLineHover, other.bandLineHover, t) ?? bandLineHover,
      bandDeep: Color.lerp(bandDeep, other.bandDeep, t) ?? bandDeep,
      borderLight: Color.lerp(borderLight, other.borderLight, t) ?? borderLight,
      borderLightHover:
          Color.lerp(borderLightHover, other.borderLightHover, t) ??
          borderLightHover,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t) ?? primaryTint,
      primaryLine: Color.lerp(primaryLine, other.primaryLine, t) ?? primaryLine,
      primaryLineStrong:
          Color.lerp(primaryLineStrong, other.primaryLineStrong, t) ??
          primaryLineStrong,
      primaryHalo: Color.lerp(primaryHalo, other.primaryHalo, t) ?? primaryHalo,
      accentHalo: Color.lerp(accentHalo, other.accentHalo, t) ?? accentHalo,
      successHalo: Color.lerp(successHalo, other.successHalo, t) ?? successHalo,
    );
  }
}
