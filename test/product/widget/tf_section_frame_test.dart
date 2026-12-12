import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_decor.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_coming_soon.dart';
import 'package:gu_teknofest/product/widget/tf_grid_pattern.dart';
import 'package:gu_teknofest/product/widget/tf_horizon_glow.dart';
import 'package:gu_teknofest/product/widget/tf_orbit_rings.dart';
import 'package:gu_teknofest/product/widget/tf_section_frame.dart';
import 'package:gu_teknofest/product/widget/tf_star_field.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

void main() {
  const colors = TfColors.light;

  group('TfSectionFrame', () {
    testWidgets(
      'üst etiketi Türkçe büyük harfe çevirir, başlık ve içeriği çizer',
      (
        tester,
      ) async {
        await tester.pumpApp(
          const SingleChildScrollView(
            child: TfSectionFrame(
              eyebrow: 'Hakkımızda',
              title: 'Kulübümüz',
              tone: TfSectionTone.surface,
              subtitle: 'Kısa açıklama',
              child: Text('içerik'),
            ),
          ),
        );

        expect(find.text('HAKKIMIZDA'), findsOneWidget);
        expect(find.text('Kulübümüz'), findsOneWidget);
        expect(find.text('Kısa açıklama'), findsOneWidget);
        expect(find.text('içerik'), findsOneWidget);
      },
    );

    testWidgets('başlık ekran okuyucuya başlık olarak bildirilir', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        const SingleChildScrollView(
          child: TfSectionFrame(
            eyebrow: 'Etiket',
            title: 'Bölüm başlığı',
            tone: TfSectionTone.surface,
            child: SizedBox.shrink(),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text('Bölüm başlığı')),
        matchesSemantics(label: 'Bölüm başlığı', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('dört genişlikte de taşmaz', (tester) async {
      for (final size in TfTestSizes.all) {
        await tester.pumpApp(
          const SingleChildScrollView(
            child: TfSectionFrame(
              eyebrow: 'Çok uzun bir üst etiket metni',
              title:
                  'Dar ekranda birkaç satıra bölünmesi gereken uzun bir başlık',
              tone: TfSectionTone.surface,
              subtitle: 'Yine uzun, birkaç satıra yayılan bir açıklama metni.',
              child: TfComingSoon(),
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull, reason: '$size');
      }
    });
  });

  group('TfSectionFrame, uzay görünümü (tone)', () {
    Color? textColor(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style?.color;

    Color? background(WidgetTester tester) {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(TfSectionFrame),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return (box.decoration as BoxDecoration).color;
    }

    testWidgets('numara iki haneli yazılır, kırmızı çizgi çizilir; numara ve '
        'çizgi ekran okuyucudan gizlidir', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        const SingleChildScrollView(
          child: TfSectionFrame(
            eyebrow: 'Hakkımızda',
            title: 'Kulübümüzü tanıyın',
            tone: TfSectionTone.surface,
            number: 1,
            child: Text('içerik'),
          ),
        ),
      );

      expect(find.text('01'), findsOneWidget);
      expect(find.text('HAKKIMIZDA'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('tf-section-accent-bar')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('01'), findsNothing);
      expect(
        tester.getSemantics(find.text('Kulübümüzü tanıyın')),
        matchesSemantics(label: 'Kulübümüzü tanıyın', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('formatNumber: 1 → 01, 12 → 12', (tester) async {
      expect(TfSectionFrame.formatNumber(1), '01');
      expect(TfSectionFrame.formatNumber(12), '12');
    });

    testWidgets('açık ton: zemin surface; etiket, numara ve başlık deep', (
      tester,
    ) async {
      await tester.pumpApp(
        const SingleChildScrollView(
          child: TfSectionFrame(
            eyebrow: 'Ekibimiz',
            title: 'Ekip',
            tone: TfSectionTone.surface,
            number: 5,
            subtitle: 'Alt metin',
          ),
        ),
      );

      expect(background(tester), colors.surface);
      expect(textColor(tester, 'EKİBİMİZ'), colors.deep);
      expect(textColor(tester, '05'), colors.deep);
      expect(textColor(tester, 'Ekip'), colors.deep);
      expect(textColor(tester, 'Alt metin'), colors.textMuted);
    });

    testWidgets('koyu tonlar: zemin brandDark / bandDeep; etiket onBrandMuted, '
        'başlık onBrand', (tester) async {
      for (final (tone, color) in [
        (TfSectionTone.dark, colors.brandDark),
        (TfSectionTone.deep, colors.bandDeep),
        (TfSectionTone.light, colors.card),
      ]) {
        await tester.pumpApp(
          SingleChildScrollView(
            child: TfSectionFrame(
              eyebrow: 'Projeler',
              title: 'Projelerimiz',
              tone: tone,
              number: 2,
            ),
          ),
        );

        expect(background(tester), color, reason: tone.name);
        expect(
          textColor(tester, 'PROJELER'),
          tone.isDark ? colors.onBrandMuted : colors.deep,
          reason: tone.name,
        );
        expect(
          textColor(tester, 'Projelerimiz'),
          tone.isDark ? colors.onBrand : colors.deep,
          reason: tone.name,
        );
      }
    });

    testWidgets('trailing masaüstünde başlığın sağında, mobilde altında', (
      tester,
    ) async {
      const trailingKey = ValueKey('trailing');
      Widget frame() => const SingleChildScrollView(
        child: TfSectionFrame(
          eyebrow: 'Projeler',
          title: 'Projelerimiz',
          tone: TfSectionTone.dark,
          trailing: SizedBox(key: trailingKey, height: TfSizes.tapTarget),
          child: Text('içerik'),
        ),
      );

      await tester.pumpApp(frame(), size: TfTestSizes.wide);
      final titleRect = tester.getRect(find.text('Projelerimiz'));
      final trailingRect = tester.getRect(find.byKey(trailingKey));
      expect(trailingRect.left, greaterThan(titleRect.right));
      expect(trailingRect.bottom, moreOrLessEquals(titleRect.bottom));
      expect(trailingRect.width, TfSizes.sectionTrailingMaxWidth);

      await tester.pumpApp(frame(), size: TfTestSizes.mobile);
      final mobileTitle = tester.getRect(find.text('Projelerimiz'));
      final mobileTrailing = tester.getRect(find.byKey(trailingKey));
      expect(mobileTrailing.top, greaterThan(mobileTitle.bottom));
    });

    testWidgets('pattern ve backdrop içeriğin arkasına çizilir; backdrop '
        'dokunmayı geçirir ve ekran okuyucudan gizlenir', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpApp(
          SingleChildScrollView(
            child: TfSectionFrame(
              eyebrow: 'Etkinlikler',
              title: 'Etkinliklerimiz',
              tone: TfSectionTone.deep,
              pattern: TfSectionPattern.grid,
              backdrop: [
                TfDecor.socialsRingOuter.positioned(TfOrbitRings.ring()),
                const Positioned.fill(child: Text('süs')),
              ],
              child: const Text('içerik'),
            ),
          ),
        );

        expect(find.byType(TfGridPattern), findsOneWidget);
        expect(find.byType(TfOrbitRings), findsOneWidget);
        expect(find.bySemanticsLabel('süs'), findsNothing);
        expect(
          find.ancestor(
            of: find.text('süs'),
            matching: find.byType(IgnorePointer),
          ),
          findsWidgets,
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('yıldız desenleri: stars yoğun, starsSparse seyrek', (
      tester,
    ) async {
      for (final (pattern, density) in [
        (TfSectionPattern.stars, TfStarDensity.dense),
        (TfSectionPattern.starsSparse, TfStarDensity.sparse),
      ]) {
        await tester.pumpApp(
          SingleChildScrollView(
            child: TfSectionFrame(
              eyebrow: 'Galeri',
              title: 'Kulüpten kareler',
              tone: TfSectionTone.dark,
              pattern: pattern,
              patternSeed: 3,
            ),
          ),
        );

        final field = tester.widget<TfStarField>(find.byType(TfStarField));
        expect(field.density, density);
        expect(field.seed, 3);
      }
    });

    testWidgets('numara yoksa yazılmaz; çizgi varsayılan olarak çizilir', (
      tester,
    ) async {
      await tester.pumpApp(
        const SingleChildScrollView(
          child: TfSectionFrame(
            eyebrow: 'Etiket',
            title: 'Başlık',
            tone: TfSectionTone.surface,
            child: SizedBox.shrink(),
          ),
        ),
      );

      expect(background(tester), colors.surface);
      expect(find.text('01'), findsNothing);
      expect(
        find.byKey(const ValueKey('tf-section-accent-bar')),
        findsOneWidget,
      );
      expect(textColor(tester, 'ETİKET'), colors.deep);
    });

    testWidgets('dört genişlikte de taşmaz (numara, trailing, desen)', (
      tester,
    ) async {
      for (final size in TfTestSizes.all) {
        await tester.pumpApp(
          SingleChildScrollView(
            child: TfSectionFrame(
              eyebrow: 'Çok uzun bir üst etiket metni ve devamı',
              title:
                  'Dar ekranda birkaç satıra bölünmesi gereken uzun bir başlık',
              tone: TfSectionTone.dark,
              number: 6,
              pattern: TfSectionPattern.stars,
              trailing: const SizedBox(height: TfSizes.searchFieldHeight),
              backdrop: [
                TfDecor.projectsRing.positioned(TfOrbitRings.ring()),
                TfDecor.projectsGlow.positioned(const TfGlowSpot()),
              ],
              child: const TfComingSoon(),
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull, reason: '$size');
      }
    });
  });

  group('TfSectionFrame.bare', () {
    testWidgets(
      'başlık çizmez; gradyan zemin, desen, süsleme, iç boşluk ve en az '
      'yükseklik çerçeveden gelir',
      (tester) async {
        const gradient = LinearGradient(
          colors: [Color(0xFF0A0E2E), Color(0xFF0E137A)],
        );
        await tester.pumpApp(
          const SingleChildScrollView(
            child: TfSectionFrame.bare(
              tone: TfSectionTone.dark,
              gradient: gradient,
              minHeight: 500,
              alignment: Alignment.center,
              padding: EdgeInsets.only(top: 40),
              pattern: TfSectionPattern.stars,
              backdrop: [Positioned.fill(child: TfHorizonGlow())],
              child: Text('hero içeriği'),
            ),
          ),
        );

        expect(find.text('hero içeriği'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('tf-section-accent-bar')),
          findsNothing,
        );
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byType(TfSectionFrame),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration;
        expect(decoration.gradient, gradient);
        expect(decoration.color, isNull);
        expect(find.byType(TfStarField), findsOneWidget);
        expect(find.byType(TfHorizonGlow), findsOneWidget);
        expect(
          tester.getSize(find.byType(TfSectionFrame)).height,
          greaterThanOrEqualTo(500),
        );
      },
    );

    testWidgets('dört genişlikte de taşmaz', (tester) async {
      for (final size in TfTestSizes.all) {
        await tester.pumpApp(
          SingleChildScrollView(
            child: TfSectionFrame.bare(
              tone: TfSectionTone.dark,
              minHeight: size.height,
              child: const Text(
                'Dar ekranda birkaç satıra bölünmesi gereken uzun bir metin',
              ),
            ),
          ),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: '$size');
      }
    });
  });

  group('TfSectionHeader', () {
    testWidgets('accentBar: false iken çizgi yok; numara yoksa yalnız etiket', (
      tester,
    ) async {
      await tester.pumpApp(
        const Center(
          child: TfSectionHeader(
            eyebrow: 'Sosyal Medya',
            title: 'Bizi takip edin',
            tone: TfSectionTone.deep,
            accentBar: false,
          ),
        ),
      );

      expect(find.text('SOSYAL MEDYA'), findsOneWidget);
      expect(find.byKey(const ValueKey('tf-section-accent-bar')), findsNothing);
    });
  });

  group('TfComingSoon', () {
    testWidgets('"yakında" başlığını ve açıklamasını gösterir', (tester) async {
      final l10n = await loadL10n();
      await tester.pumpApp(const Center(child: TfComingSoon()));

      expect(find.text(l10n.comingSoonTitle), findsOneWidget);
      expect(find.text(l10n.comingSoonBody), findsOneWidget);
    });
  });
}
