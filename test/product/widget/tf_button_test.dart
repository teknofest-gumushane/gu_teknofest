import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

/// Butonun yüzeyini çizen [Material].
Material _surface(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(
        of: find.byType(FilledButton),
        matching: find.byType(Material),
      )
      .first,
);

/// Butonun kenarlığı (yüzey şeklinden).
BorderSide _side(WidgetTester tester) =>
    (_surface(tester).shape! as OutlinedBorder).side;

/// Butonun yazı rengi (yüzeyin [TextStyle]'ından).
Color? _foreground(WidgetTester tester) => _surface(tester).textStyle?.color;

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfButton, primary', () {
    testWidgets('basılınca geri çağrıyı çalıştırır', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: TfButton(label: l10n.navJoin, onPressed: () => taps++),
        ),
      );

      await tester.tap(find.text(l10n.navJoin));

      expect(taps, 1);
    });

    testWidgets('varsayılan zemin primary, yazı onBrand; hover zemin accent', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(label: l10n.navJoin, onPressed: () {}),
        ),
      );

      expect(_surface(tester).color, colors.primary);
      expect(_foreground(tester), colors.onBrand);
      expect(_side(tester), BorderSide.none);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfButton)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, colors.accent);
    });

    testWidgets('onPressed yoksa devre dışıdır ve zemin textSubtle olur', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(
        Center(child: TfButton(label: l10n.navJoin, onPressed: null)),
      );

      expect(_surface(tester).color, colors.textSubtle);
      expect(
        tester.getSemantics(find.byType(TfButton)),
        isSemantics(
          label: l10n.navJoin,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      semantics.dispose();
    });

    testWidgets('dokunma yüksekliği en az tapTarget', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfButton(label: l10n.navJoin, onPressed: () {}),
        ),
      );

      expect(
        tester.getSize(find.byType(TfButton)).height,
        greaterThanOrEqualTo(TfSizes.tapTarget),
      );
    });

    testWidgets('expand: true tüm genişliği kaplar', (tester) async {
      await tester.pumpApp(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: TfSizes.drawerWidth,
            child: TfButton(
              label: l10n.navJoin,
              onPressed: () {},
              expand: true,
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(TfButton)).width, TfSizes.drawerWidth);
    });
  });

  group('TfButton, secondary', () {
    testWidgets('açık zemin: saydam zemin, kenarlık ve yazı primary', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navProjects,
            variant: TfButtonVariant.secondary,
            onPressed: () {},
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_foreground(tester), colors.primary);
      expect(_side(tester).color, colors.primary);
      expect(_side(tester).width, TfSizes.borderThin);
    });

    testWidgets('açık zemin hover: kenarlık ve yazı accent', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navProjects,
            variant: TfButtonVariant.secondary,
            onPressed: () {},
          ),
        ),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfButton)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, Colors.transparent);
      expect(_foreground(tester), colors.accent);
      expect(_side(tester).color, colors.accent);
    });

    testWidgets('açık zemin devre dışı: kenarlık ve yazı textSubtle', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navProjects,
            variant: TfButtonVariant.secondary,
            onPressed: null,
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_foreground(tester), colors.textSubtle);
      expect(_side(tester).color, colors.textSubtle);
    });

    testWidgets('onBrand: saydam zemin, onBrand kenarlık/yazı; hover glass', (
      tester,
    ) async {
      await tester.pumpApp(
        ColoredBox(
          color: colors.brandDark,
          child: Center(
            child: TfButton(
              label: l10n.navProjects,
              variant: TfButtonVariant.secondary,
              onBrand: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_foreground(tester), colors.onBrand);
      expect(_side(tester).color, colors.onBrand);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfButton)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, colors.glass);
      expect(_foreground(tester), colors.onBrand);
      expect(_side(tester).color, colors.onBrand);
    });
  });

  group('TfButton, danger', () {
    testWidgets('danger zemin ve yazı renklerini kullanır', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.commonDelete,
            variant: TfButtonVariant.danger,
            onPressed: () {},
          ),
        ),
      );

      expect(_surface(tester).color, colors.danger);
      expect(_foreground(tester), colors.onBrand);
    });

    testWidgets('danger devre dışı ve yükleniyor durumlarını destekler', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.commonDelete,
            variant: TfButtonVariant.danger,
            onPressed: null,
          ),
        ),
      );
      expect(_surface(tester).color, colors.textSubtle);

      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.commonDelete,
            variant: TfButtonVariant.danger,
            isLoading: true,
            onPressed: () {},
          ),
        ),
        settle: false,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('danger hover primary ile aynı vurgu rengini kullanır', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.commonDelete,
            variant: TfButtonVariant.danger,
            onPressed: () {},
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfButton)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(_surface(tester).color, colors.accent);
    });
  });

  group('TfButton, klavye ve odak', () {
    testWidgets('açık zeminde odak çerçevesi deep; Enter ve Space çalışır', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: TfButton(label: l10n.navJoin, onPressed: () => taps++),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_side(tester).color, colors.deep);
      expect(_side(tester).width, TfSizes.focusRing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(taps, 2);
    });

    testWidgets('mor zeminde (onBrand) odak çerçevesi onBrand olur', (
      tester,
    ) async {
      // light (beyaz dolgu) ve outline (açık zemin) odakta deep çerçeve alır;
      // ayrı testte denenir.
      final variants = TfButtonVariant.values.where(
        (v) => v != TfButtonVariant.light && v != TfButtonVariant.outline,
      );
      for (final variant in variants) {
        await tester.pumpApp(
          ColoredBox(
            color: colors.brandDark,
            child: Center(
              child: TfButton(
                label: l10n.navJoin,
                variant: variant,
                onBrand: true,
                onPressed: () {},
              ),
            ),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(_side(tester).color, colors.onBrand, reason: variant.name);
        expect(_side(tester).width, TfSizes.focusRing, reason: variant.name);
      }
    });

    testWidgets('web Enter niyeti (ButtonActivateIntent) çalıştırır', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: TfButton(label: l10n.navJoin, onPressed: () => taps++),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      Actions.maybeInvoke(
        primaryFocus!.context!,
        const ButtonActivateIntent(),
      );
      await tester.pump();

      expect(taps, 1);
    });
  });

  group('TfButton, yükleniyor ve ikon', () {
    testWidgets(
      'isLoading: basılamaz, gösterge görünür, aktif renk ve genişlik korunur',
      (tester) async {
        var taps = 0;
        await tester.pumpApp(
          Center(
            child: TfButton(label: l10n.navJoin, onPressed: () => taps++),
          ),
        );
        final idleWidth = tester.getSize(find.byType(TfButton)).width;

        await tester.pumpApp(
          Center(
            child: TfButton(
              label: l10n.navJoin,
              isLoading: true,
              onPressed: () => taps++,
            ),
          ),
          settle: false,
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(
          tester
              .widget<CircularProgressIndicator>(
                find.byType(CircularProgressIndicator),
              )
              .color,
          colors.onBrand,
        );
        expect(_surface(tester).color, colors.primary);
        expect(tester.getSize(find.byType(TfButton)).width, idleWidth);

        await tester.tap(find.byType(TfButton));
        await tester.pump();
        expect(taps, 0);
      },
    );

    testWidgets('isLoading secondary açık zeminde gösterge primary renktedir', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navProjects,
            variant: TfButtonVariant.secondary,
            isLoading: true,
            onPressed: () {},
          ),
        ),
        settle: false,
      );

      expect(_side(tester).color, colors.primary);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .color,
        colors.primary,
      );
    });

    testWidgets(
      'isLoading: ekran okuyucuya buttonLoadingSemantics bildirilir',
      (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpApp(
          Center(
            child: TfButton(
              label: l10n.navJoin,
              isLoading: true,
              onPressed: () {},
            ),
          ),
          settle: false,
        );

        expect(
          tester.getSemantics(find.byType(TfButton)),
          isSemantics(
            label: l10n.buttonLoadingSemantics(l10n.navJoin),
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        semantics.dispose();
      },
    );

    testWidgets('isLoading ve hareket azaltılmışken yazı kalır, gösterge yok', (
      tester,
    ) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: Center(
              child: TfButton(
                label: l10n.navJoin,
                isLoading: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      final visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isTrue);
      expect(find.text(l10n.navJoin), findsOneWidget);
    });

    testWidgets('icon verilince TfIcon (iconSm) çizilir', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navProjects,
            icon: TfIcons.arrowForward,
            onPressed: () {},
          ),
        ),
      );

      final icon = tester.widget<TfIcon>(find.byType(TfIcon));
      expect(icon.icon, TfIcons.arrowForward);
      expect(icon.size, TfSizes.iconSm);
    });
  });

  group('TfButton, genişlikler', () {
    for (final size in TfTestSizes.all) {
      testWidgets('uzun etiketle taşma yok: ${size.width.toInt()} px', (
        tester,
      ) async {
        final long = [for (var i = 0; i < 6; i++) l10n.notFoundBody].join(' ');
        await tester.pumpApp(
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TfButton(label: long, onPressed: () {}),
                TfButton(
                  label: long,
                  variant: TfButtonVariant.secondary,
                  icon: TfIcons.arrowForward,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });

  group('TfButton, uzay varyantları', () {
    Future<void> hover(WidgetTester tester) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(TfButton)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
    }

    Widget onDark(Widget child) => ColoredBox(
      color: colors.brandDark,
      child: Center(child: child),
    );

    testWidgets('light: zemin card, yazı deep; hover zemin accent, yazı '
        'onBrand', (tester) async {
      await tester.pumpApp(
        onDark(
          TfButton(
            label: l10n.navJoin,
            variant: TfButtonVariant.light,
            onPressed: () {},
          ),
        ),
      );

      expect(_surface(tester).color, colors.card);
      expect(_foreground(tester), colors.deep);
      expect(_side(tester), BorderSide.none);

      await hover(tester);

      expect(_surface(tester).color, colors.accent);
      expect(_foreground(tester), colors.onBrand);
    });

    testWidgets('light devre dışı: zemin bandLineStrong, yazı onBrandSubtle', (
      tester,
    ) async {
      await tester.pumpApp(
        onDark(
          TfButton(
            label: l10n.navJoin,
            variant: TfButtonVariant.light,
            onPressed: null,
          ),
        ),
      );

      expect(_surface(tester).color, colors.bandLineStrong);
      expect(_foreground(tester), colors.onBrandSubtle);
    });

    testWidgets('ghost: saydam, bandLineStrong çerçeve, yazı onBrand; hover '
        'bandHover zemin, bandLineHover çerçeve', (tester) async {
      await tester.pumpApp(
        onDark(
          TfButton(
            label: l10n.navProjects,
            variant: TfButtonVariant.ghost,
            onPressed: () {},
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_foreground(tester), colors.onBrand);
      expect(_side(tester).color, colors.bandLineStrong);

      await hover(tester);

      expect(_surface(tester).color, colors.bandHover);
      expect(_side(tester).color, colors.bandLineHover);
    });

    testWidgets('ghost devre dışı: çerçeve bandLine, yazı onBrandSubtle', (
      tester,
    ) async {
      await tester.pumpApp(
        onDark(
          TfButton(
            label: l10n.navProjects,
            variant: TfButtonVariant.ghost,
            onPressed: null,
          ),
        ),
      );

      expect(_side(tester).color, colors.bandLine);
      expect(_foreground(tester), colors.onBrandSubtle);
    });

    testWidgets('outline: saydam, primaryLine çerçeve, yazı deep; hover '
        'primaryTint zemin, primary çerçeve', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navProjects,
            variant: TfButtonVariant.outline,
            onPressed: () {},
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_foreground(tester), colors.deep);
      expect(_side(tester).color, colors.primaryLine);

      await hover(tester);

      expect(_surface(tester).color, colors.primaryTint);
      expect(_side(tester).color, colors.primary);
    });

    testWidgets('odak çerçevesi: ghost onBrand; light ve outline deep', (
      tester,
    ) async {
      const variants = [
        TfButtonVariant.ghost,
        TfButtonVariant.light,
        TfButtonVariant.outline,
      ];
      for (final variant in variants) {
        await tester.pumpApp(
          onDark(
            TfButton(label: l10n.navJoin, variant: variant, onPressed: () {}),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        final focusColor = variant == TfButtonVariant.ghost
            ? colors.onBrand
            : colors.deep;
        expect(_side(tester).color, focusColor, reason: variant.name);
        expect(_side(tester).width, TfSizes.focusRing, reason: variant.name);
      }
    });

    testWidgets('large: en az buttonHeightLarge yükseklik, büyük ikon', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navJoin,
            size: TfButtonSize.large,
            trailingIcon: TfIcons.arrowForward,
            onPressed: () {},
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(TfButton)).height,
        greaterThanOrEqualTo(TfSizes.buttonHeightLarge),
      );
      expect(
        tester.widget<TfIcon>(find.byType(TfIcon)).size,
        TfSizes.buttonIconLarge,
      );
    });

    testWidgets('trailingIcon üzerine gelince iconNudge kadar sağa kayar', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfButton(
            label: l10n.navJoin,
            trailingIcon: TfIcons.arrowForward,
            onPressed: () {},
          ),
        ),
      );
      final finder = find.byKey(const ValueKey('tf-button-trailing-icon'));
      final before = tester.getTopLeft(find.byType(TfIcon)).dx;
      expect(finder, findsOneWidget);

      await hover(tester);

      final after = tester.getTopLeft(find.byType(TfIcon)).dx;
      expect(after - before, moreOrLessEquals(TfSizes.iconNudge));
    });

    testWidgets('glow: birincil butonda mavi ışıma; hover kırmızı; devre '
        'dışıyken yok', (tester) async {
      BoxDecoration? glow() {
        final finder = find.descendant(
          of: find.byType(TfButton),
          matching: find.byType(AnimatedContainer),
        );
        if (finder.evaluate().isEmpty) return null;
        return tester.widget<AnimatedContainer>(finder.first).decoration
            as BoxDecoration?;
      }

      await tester.pumpApp(
        Center(
          child: TfButton(label: l10n.navJoin, glow: true, onPressed: () {}),
        ),
      );
      expect(glow()?.boxShadow, TfShadows.buttonPrimary);

      await hover(tester);
      expect(glow()?.boxShadow, TfShadows.buttonAccent);

      await tester.pumpApp(
        Center(
          child: TfButton(label: l10n.navJoin, glow: true, onPressed: null),
        ),
      );
      expect(glow(), isNull);
    });

    testWidgets('light yükleniyor: bekleme göstergesi deep', (tester) async {
      await tester.pumpApp(
        onDark(
          TfButton(
            label: l10n.navJoin,
            variant: TfButtonVariant.light,
            isLoading: true,
            onPressed: () {},
          ),
        ),
        settle: false,
      );

      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .color,
        colors.deep,
      );
    });

    for (final size in TfTestSizes.all) {
      testWidgets('uzay varyantları taşmaz: ${size.width.toInt()} px', (
        tester,
      ) async {
        final long = [for (var i = 0; i < 4; i++) l10n.notFoundBody].join(' ');
        await tester.pumpApp(
          onDark(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final variant in [
                  TfButtonVariant.light,
                  TfButtonVariant.ghost,
                  TfButtonVariant.outline,
                ])
                  TfButton(
                    label: long,
                    variant: variant,
                    size: TfButtonSize.large,
                    trailingIcon: TfIcons.arrowForward,
                    onPressed: () {},
                  ),
              ],
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
