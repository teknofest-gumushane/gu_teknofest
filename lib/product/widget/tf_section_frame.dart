import 'package:flutter/widgets.dart';
import 'package:gu_teknofest/product/extension/build_context_responsive_x.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/extension/string_x.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_radius.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_max_width_box.dart';
import 'package:gu_teknofest/product/widget/tf_shooting_star.dart';
import 'package:gu_teknofest/product/widget/tf_space_backdrop.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';

/// Bölüm bandının tonu (uzay görünümü, #123): zemin rengi ve metin renkleri.
enum TfSectionTone {
  /// Açık sayfa zemini (`surface` #EEF6FA); uzun metinli bölümler.
  surface,

  /// Beyaz zemin (`card`).
  light,

  /// Koyu lacivert bant (`brandDark`).
  dark,

  /// Deep tonlu koyu bant (`bandDeep` #0C1050).
  deep,
}

/// [TfSectionTone] renkleri. Bant içindeki öğeler de aynı renkleri kullanır.
extension TfSectionToneX on TfSectionTone {
  /// Koyu bant mı (metinler açık renk).
  bool get isDark => this == TfSectionTone.dark || this == TfSectionTone.deep;

  /// Bandın zemin rengi.
  Color backgroundOf(TfColors colors) => switch (this) {
    TfSectionTone.surface => colors.surface,
    TfSectionTone.light => colors.card,
    TfSectionTone.dark => colors.brandDark,
    TfSectionTone.deep => colors.bandDeep,
  };

  /// Başlık ve bölüm numarası rengi.
  Color titleOf(TfColors colors) => isDark ? colors.onBrand : colors.deep;

  /// Üst etiket metni rengi (açık zeminde küçük metin kırmızı değil deep).
  Color eyebrowOf(TfColors colors) =>
      isDark ? colors.onBrandMuted : colors.deep;

  /// İkincil metin rengi.
  Color mutedOf(TfColors colors) =>
      isDark ? colors.onBrandMuted : colors.textMuted;
}

/// Bandın tamamına yayılan süsleme deseni.
enum TfSectionPattern {
  /// Desen yok.
  none,

  /// Yoğun yıldızlar ([TfStarDensity.dense]).
  stars,

  /// Hero yıldızları ([TfStarDensity.hero]): durağan görüntüsü [stars] ile
  /// aynı; tam hareketteyken ek bir katmanla yaklaşık %50 daha çok yıldız.
  heroStars,

  /// Seyrek yıldızlar ([TfStarDensity.sparse]).
  starsSparse,

  /// Kenarlara doğru kaybolan ızgara ([TfGridPattern]).
  grid,
}

/// Genel sayfadaki bir bölümün ortak çerçevesi: üst etiket, başlık, isteğe
/// bağlı alt metin ve içerik. Her bölüm bununla başlar; böylece boşluklar ve
/// başlık stilleri tüm sayfada aynı kalır.
///
/// Uzay görünümü (#123): "01 ── HAKKIMIZDA" üst etiketi ([number], kırmızı
/// [accentBar]), büyük başlık (`sectionTitle`), başlığın sağında isteğe bağlı
/// araç ([trailing], ör. arama kutusu), [tone]'a göre zemin ve renkler,
/// [pattern] deseni ve [backdrop] süslemeleri.
///
/// [TfSectionFrame.bare] başlığı kendi düzeninde çizen bölüm (hero) içindir:
/// zemin (isteğe bağlı [gradient]), desen, süslemeler, iç boşluk ve en fazla
/// içerik genişliği yine çerçeveden gelir; başlık ve içerik [child]'dadır.
///
/// Hareket (D-52) isteğe bağlıdır ve [motion] ile açıkça istenir: hero
/// [TfSpaceMotion.full], koyu bantlar (Projeler, Sosyal medya)
/// [TfSpaceMotion.twinkle]; verilmezse bant durağandır.
class TfSectionFrame extends StatelessWidget {
  /// Çerçeve oluşturur.
  const TfSectionFrame({
    required String this.eyebrow,
    required String this.title,
    required this.tone,
    this.child,
    this.subtitle,
    this.number,
    this.accentBar = true,
    this.trailing,
    this.trailingMaxWidth = TfSizes.sectionTrailingMaxWidth,
    this.pattern = TfSectionPattern.none,
    this.patternSeed = 0,
    this.backdrop = const [],
    this.motion,
    this.patternMotionOnly = false,
    super.key,
  }) : assert(
         motion == null ||
             pattern == TfSectionPattern.stars ||
             pattern == TfSectionPattern.heroStars ||
             pattern == TfSectionPattern.starsSparse,
         'motion yalnız yıldız deseniyle anlamlıdır',
       ),
       assert(
         !patternMotionOnly || motion != null,
         'patternMotionOnly yalnız motion verilince anlamlıdır',
       ),
       gradient = null,
       padding = null,
       minHeight = 0,
       alignment = AlignmentDirectional.topStart;

  /// Başlıksız çerçeve: [child] başlığı da kendi düzeninde çizer (ör. hero).
  /// [padding] verilmezse bölüm dikey boşluğu kullanılır; [minHeight] bandın
  /// en az yüksekliği, [alignment] içeriğin band içindeki hizasıdır.
  const TfSectionFrame.bare({
    required Widget this.child,
    required this.tone,
    this.gradient,
    this.padding,
    this.minHeight = 0,
    this.alignment = AlignmentDirectional.topStart,
    this.pattern = TfSectionPattern.none,
    this.patternSeed = 0,
    this.backdrop = const [],
    this.motion,
    this.patternMotionOnly = false,
    super.key,
  }) : assert(
         motion == null ||
             pattern == TfSectionPattern.stars ||
             pattern == TfSectionPattern.heroStars ||
             pattern == TfSectionPattern.starsSparse,
         'motion yalnız yıldız deseniyle anlamlıdır',
       ),
       assert(
         !patternMotionOnly || motion != null,
         'patternMotionOnly yalnız motion verilince anlamlıdır',
       ),
       eyebrow = null,
       title = null,
       subtitle = null,
       number = null,
       accentBar = false,
       trailing = null,
       trailingMaxWidth = TfSizes.sectionTrailingMaxWidth;

  /// Başlığın üstündeki küçük etiket (büyük harfe çevrilir); başlıksız
  /// çerçevede `null`.
  final String? eyebrow;

  /// Bölüm başlığı; başlıksız çerçevede `null`.
  final String? title;

  /// Başlığın altındaki açıklama.
  final String? subtitle;

  /// Bölüm içeriği; `null` ise yalnız başlık (ve [trailing]) çizilir.
  final Widget? child;

  /// Bant tonu: zemin rengi ve metin renkleri.
  final TfSectionTone tone;

  /// Bölüm numarası (1 → "01"); ekran okuyucudan gizlenir.
  final int? number;

  /// Üst etiketin önündeki kırmızı çizgi.
  final bool accentBar;

  /// Başlığın sağındaki araç (mobilde başlığın altında, tam genişlikte).
  final Widget? trailing;

  /// [trailing]'in en fazla genişliği (en fazla satırın yarısı).
  final double trailingMaxWidth;

  /// Bandın tamamına yayılan desen.
  final TfSectionPattern pattern;

  /// Yıldız deseninin yerleşim tohumu.
  final int patternSeed;

  /// İçeriğin arkasındaki süslemeler (`Stack` çocukları; genelde
  /// `TfDecor.xRing.positioned(TfOrbitRings.ring())`). Dokunmayı geçirir,
  /// ekran okuyucudan gizlenir, bant kenarında kırpılır.
  final List<Widget> backdrop;

  /// Zemin gradyanı; verilirse [tone] zemin rengi yerine çizilir (metin
  /// renkleri yine [tone]'dan gelir).
  final Gradient? gradient;

  /// İç boşluk; `null` ise bölüm dikey boşluğu.
  final EdgeInsetsGeometry? padding;

  /// Bandın en az yüksekliği.
  final double minHeight;

  /// İçeriğin band içindeki hizası (band [minHeight] ile içerikten uzunsa).
  final AlignmentGeometry alignment;

  /// Hareketli arka plan (D-52); `null` ise bant durağandır. Verilirse bant
  /// kendi [TfSpaceBackdrop] saatiyle sarılır ve yıldız deseni hareketlenir:
  ///
  /// - [TfSpaceMotion.full] (yalnız hero): yıldızlar göz kırpar ve kayar,
  ///   ara sıra kayan yıldız ([TfShootingStar]) geçer; içerikteki süslemeler
  ///   de saati kullanabilir (ör. `TfOrbitRings.hero(animated: true)`).
  /// - [TfSpaceMotion.twinkle] (koyu bantlar): yıldızlar yalnız yerinde göz
  ///   kırpar; kayma, kayan yıldız ve yörünge hareketi yoktur.
  ///
  /// [backdrop] süslemeleri (halkalar, ışık lekesi) her iki kipte durağandır.
  /// Hareket azaltma açıkken ya da bant ekranda değilken durağandır.
  ///
  /// Yalnız yıldız desenleriyle ([TfSectionPattern.stars],
  /// [TfSectionPattern.heroStars], [TfSectionPattern.starsSparse]) verilir;
  /// başka desende hareket edecek bir şey yoktur.
  final TfSpaceMotion? motion;

  /// Yıldız deseni yalnız saat çalışırken çizilsin mi (`TfStarField
  /// .motionOnly`): hareket azaltma açıkken bant desensiz kalır. #125'ten
  /// önce yıldızı olmayan bantlar (Projeler) içindir; hareket azaltma
  /// açıkken görüntüleri bugünküyle aynı kalır (D-52). [motion] gerektirir.
  final bool patternMotionOnly;

  /// [number]'ı iki haneli yazar: 1 → "01".
  static String formatNumber(int number) => number.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final colors = context.tf.colors;
    final child = this.child;
    final headerGap = context.isDesktop ? TfSpacing.s48 : TfSpacing.s32;

    final eyebrow = this.eyebrow;
    final title = this.title;
    final hasHeading = eyebrow != null && title != null;

    final content = Padding(
      padding:
          padding ?? EdgeInsets.symmetric(vertical: context.sectionSpacing),
      child: TfMaxWidthBox(
        child: !hasHeading
            ? (child ?? const SizedBox.shrink())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeading(context, eyebrow, title),
                  ..._buildSubtitle(context),
                  if (child != null) ...[
                    SizedBox(height: headerGap),
                    child,
                  ],
                ],
              ),
      ),
    );

    final layers = <Widget>[
      ..._patternLayer(),
      if (backdrop.isNotEmpty)
        ...backdrop.map(
          (layer) => layer is Positioned
              ? Positioned(
                  left: layer.left,
                  top: layer.top,
                  right: layer.right,
                  bottom: layer.bottom,
                  width: layer.width,
                  height: layer.height,
                  child: IgnorePointer(
                    child: ExcludeSemantics(child: layer.child),
                  ),
                )
              : IgnorePointer(child: ExcludeSemantics(child: layer)),
        ),
    ];

    final Widget band = layers.isEmpty
        ? (minHeight > 0
              ? Align(alignment: alignment, child: content)
              : content)
        // Stack varsayılan olarak kenarda kırpar: taşan süslemeler görünmez.
        : Stack(alignment: alignment, children: [...layers, content]);

    final framed = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? tone.backgroundOf(colors) : null,
        gradient: gradient,
      ),
      child: minHeight > 0
          ? ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: band,
            )
          : band,
    );
    final motion = this.motion;
    return motion == null
        ? framed
        : TfSpaceBackdrop(motion: motion, child: framed);
  }

  List<Widget> _patternLayer() {
    final animated = motion != null;
    Widget stars(TfStarDensity density) => Positioned.fill(
      child: TfStarField(
        density: density,
        seed: patternSeed,
        animated: animated,
        motionOnly: patternMotionOnly,
      ),
    );
    return [
      ...switch (pattern) {
        TfSectionPattern.none => const <Widget>[],
        TfSectionPattern.stars => [stars(TfStarDensity.dense)],
        TfSectionPattern.heroStars => [stars(TfStarDensity.hero)],
        TfSectionPattern.starsSparse => [stars(TfStarDensity.sparse)],
        TfSectionPattern.grid => const [
          Positioned.fill(child: TfGridPattern()),
        ],
      },
      if (motion == TfSpaceMotion.full)
        const Positioned.fill(child: TfShootingStar()),
    ];
  }

  Widget _buildHeading(BuildContext context, String eyebrow, String title) {
    final heading = TfSectionHeader(
      eyebrow: eyebrow,
      title: title,
      tone: tone,
      number: number,
      accentBar: accentBar,
    );
    final trailing = this.trailing;
    if (trailing == null) return heading;
    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [heading, TfGap.h24, trailing],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = constraints.maxWidth / 2;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: heading),
            TfGap.w40,
            SizedBox(
              width: trailingMaxWidth < half ? trailingMaxWidth : half,
              child: trailing,
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildSubtitle(BuildContext context) {
    final subtitle = this.subtitle;
    if (subtitle == null) return const [];
    final tf = context.tf;
    return [
      TfGap.h16,
      Text(
        subtitle,
        style: tf.text.bodyLarge.copyWith(color: tone.mutedOf(tf.colors)),
      ),
    ];
  }
}

/// Uzay görünümü bölüm başlığı: "01 ── HAKKIMIZDA" üst etiketi ve altında
/// büyük başlık. [TfSectionFrame] kullanır; başlığı çerçeveden ayrı bir
/// düzende (ör. içerikle yan yana) çizmek isteyen bölüm doğrudan kullanır.
///
/// Numara ve kırmızı çizgi ekran okuyucudan gizlenir; başlık ekran okuyucuya
/// başlık (`header`) olarak bildirilir.
class TfSectionHeader extends StatelessWidget {
  /// Başlık oluşturur.
  const TfSectionHeader({
    required this.eyebrow,
    required this.title,
    this.tone = TfSectionTone.surface,
    this.number,
    this.accentBar = true,
    super.key,
  });

  /// Üst etiket (büyük harfe çevrilir).
  final String eyebrow;

  /// Başlık.
  final String title;

  /// Renklerin seçildiği bant tonu.
  final TfSectionTone tone;

  /// Bölüm numarası (1 → "01").
  final int? number;

  /// Üst etiketin önündeki kırmızı çizgi.
  final bool accentBar;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final colors = tf.colors;
    final number = this.number;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (number != null) ...[
              ExcludeSemantics(
                child: Text(
                  TfSectionFrame.formatNumber(number),
                  style: tf.text.eyebrowNumber.copyWith(
                    color: tone.titleOf(colors),
                  ),
                ),
              ),
              TfGap.w12,
            ],
            if (accentBar) ...[
              ExcludeSemantics(
                child: Container(
                  key: const ValueKey('tf-section-accent-bar'),
                  width: TfSizes.eyebrowBar,
                  height: TfSizes.accentBarThickness,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    borderRadius: TfRadius.smAll,
                  ),
                ),
              ),
              TfGap.w12,
            ],
            Flexible(
              child: Text(
                eyebrow.trUpper(),
                style: tf.text.eyebrow.copyWith(color: tone.eyebrowOf(colors)),
              ),
            ),
          ],
        ),
        const SizedBox(height: TfSpacing.s14),
        Semantics(
          header: true,
          child: Text(
            title,
            style: tf.text.sectionTitle.copyWith(color: tone.titleOf(colors)),
          ),
        ),
      ],
    );
  }
}
