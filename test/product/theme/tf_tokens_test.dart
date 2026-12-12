import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_gradients.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_typography.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const colors = TfColors.light;

  group('TfColors, uzay tonları', () {
    test('saydam tonlar paletin renklerinden türetilir', () {
      expect(colors.onBrandSubtle.withValues(alpha: 1), colors.onBrand);
      expect(colors.onBrandSubtle.a, closeTo(0.64, 0.01));
      expect(colors.bandCard.a, closeTo(0.04, 0.01));
      expect(colors.bandLine.a, closeTo(0.12, 0.01));
      expect(colors.bandLineStrong.a, closeTo(0.24, 0.01));
      expect(colors.borderLight.withValues(alpha: 1), colors.primary);
      expect(colors.primaryLine.withValues(alpha: 1), colors.primary);
      expect(colors.accentHalo.withValues(alpha: 1), colors.accent);
    });

    test('bandDeep, deep %45 tonunun brandDark üstündeki karışımıdır', () {
      final blended = Color.alphaBlend(
        colors.deep.withValues(alpha: 0.45),
        colors.brandDark,
      );
      expect(
        (blended.r * 255).round(),
        closeTo((colors.bandDeep.r * 255).round(), 1),
      );
      expect(
        (blended.g * 255).round(),
        closeTo((colors.bandDeep.g * 255).round(), 1),
      );
      expect(
        (blended.b * 255).round(),
        closeTo((colors.bandDeep.b * 255).round(), 1),
      );
    });

    test('copyWith ve lerp yeni alanları taşır', () {
      final changed = colors.copyWith(bandDeep: colors.accent);
      expect(changed.bandDeep, colors.accent);
      expect(changed.bandLine, colors.bandLine);
      expect(colors.lerp(changed, 1).bandDeep, colors.accent);
      expect(colors.lerp(changed, 0).bandDeep, colors.bandDeep);
      expect(colors.lerp(null, 0.5), colors);
    });
  });

  group('TfTypography, uzay stilleri', () {
    test('hero başlığı: masaüstü 76, tablet 56, mobil 40; 600', () {
      expect(TfTypography.forWidth(1440).heroDisplay.fontSize, 76);
      expect(TfTypography.forWidth(768).heroDisplay.fontSize, 56);
      expect(TfTypography.forWidth(320).heroDisplay.fontSize, 40);
      expect(
        TfTypography.forWidth(320).heroDisplay.fontWeight,
        TfTypography.semiBold,
      );
      expect(
        TfTypography.forWidth(1440).heroDisplay.letterSpacing,
        moreOrLessEquals(-1.9),
      );
    });

    test('istatistik rakamı 56 / 36; bölüm başlığı 40 / 30', () {
      expect(TfTypography.forWidth(1440).statNumber.fontSize, 56);
      expect(TfTypography.forWidth(320).statNumber.fontSize, 36);
      expect(TfTypography.forWidth(1024).sectionTitle.fontSize, 40);
      expect(TfTypography.forWidth(768).sectionTitle.fontSize, 30);
    });

    test('küçük stiller', () {
      final text = TfTypography.forWidth(1024);
      expect(text.labelLarge.fontSize, 15);
      expect(text.bodyMedium.fontSize, 15);
      expect(text.titleSmall.fontSize, 18);
      expect(text.overline.letterSpacing, 1.68);
      expect(text.eyebrowNumber.letterSpacing, 1.04);
    });
  });

  group('TfSectionTone', () {
    test('zemin ve metin renkleri', () {
      expect(TfSectionTone.surface.backgroundOf(colors), colors.surface);
      expect(TfSectionTone.light.backgroundOf(colors), colors.card);
      expect(TfSectionTone.dark.backgroundOf(colors), colors.brandDark);
      expect(TfSectionTone.deep.backgroundOf(colors), colors.bandDeep);
      expect(TfSectionTone.surface.eyebrowOf(colors), colors.deep);
      expect(TfSectionTone.dark.eyebrowOf(colors), colors.onBrandMuted);
      expect(TfSectionTone.deep.titleOf(colors), colors.onBrand);
      expect(TfSectionTone.light.mutedOf(colors), colors.textMuted);
      expect(TfSectionTone.dark.isDark, isTrue);
      expect(TfSectionTone.surface.isDark, isFalse);
    });
  });

  group('TfGradients ve TfShadows', () {
    test('gradyanlar paletin renkleriyle başlar ve biter', () {
      expect(TfGradients.featureCard.colors.first, colors.primary);
      expect(TfGradients.featureCard.colors.last, colors.brandDark);
      expect(TfGradients.joinPanel.colors.last, TfColors.heroGlow);
      expect(TfGradients.memberBand.colors.last, colors.primary);
      expect(TfGradients.stepIcon.colors, [colors.primary, colors.deep]);
      expect(TfGradients.footerLine.colors[2], colors.accent);
      expect(TfGradients.hero.stops, [0, 0.55, 1]);
    });

    test('halo: verilen renkte haloWidth yayılımlı düz gölge', () {
      final halo = TfShadows.halo(colors.accentHalo).single;
      expect(halo.color, colors.accentHalo);
      expect(halo.spreadRadius, TfSizes.haloWidth);
      expect(halo.blurRadius, 0);
    });
  });
}
