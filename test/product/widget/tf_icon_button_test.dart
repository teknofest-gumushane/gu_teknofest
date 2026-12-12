import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_shadows.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

/// İkon butonunun yüzeyini çizen [Material].
Material _surface(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(of: find.byType(TextButton), matching: find.byType(Material))
      .first,
);

/// İkon butonunun kenarlığı.
BorderSide _side(WidgetTester tester) =>
    (_surface(tester).shape! as OutlinedBorder).side;

/// Çizilen ikonun aldığı renk (`IconTheme` üzerinden).
Color? _iconColor(WidgetTester tester) =>
    tester.widget<Icon>(find.byType(Icon)).color;

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfIconButton, etkileşim ve erişilebilirlik', () {
    testWidgets('ipucu ve ekran okuyucu etiketi label ile eşleşir', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.close,
            label: l10n.navCloseMenu,
            onPressed: () {},
          ),
        ),
      );

      expect(find.byTooltip(l10n.navCloseMenu), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(TfIconButton)),
        isSemantics(
          label: l10n.navCloseMenu,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('basınca geri çağrı çalışır; onPressed null iken çalışmaz', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.close,
            label: l10n.navCloseMenu,
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.tap(find.byType(TfIconButton));
      expect(taps, 1);

      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.close,
            label: l10n.navCloseMenu,
            onPressed: null,
          ),
        ),
      );

      await tester.tap(find.byType(TfIconButton));
      expect(taps, 1);
      expect(_iconColor(tester), colors.textSubtle);
    });

    testWidgets('boyutu en az tapTarget × tapTarget', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.menu,
            label: l10n.navOpenMenu,
            onPressed: () {},
          ),
        ),
      );

      final size = tester.getSize(find.byType(TfIconButton));
      expect(size.width, greaterThanOrEqualTo(TfSizes.tapTarget));
      expect(size.height, greaterThanOrEqualTo(TfSizes.tapTarget));
      expect(find.byType(TfIcon), findsOneWidget);
    });

    testWidgets('Tab ile odaklanır, Enter ve Space ile çalışır', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.close,
            label: l10n.navCloseMenu,
            onPressed: () => taps++,
          ),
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

    testWidgets('web Enter niyeti (ButtonActivateIntent) çalıştırır', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.close,
            label: l10n.navCloseMenu,
            onPressed: () => taps++,
          ),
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

  group('TfIconButton, görünümler', () {
    testWidgets('açık zemin: ikon deep; hover zemin surface, ikon primary', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.close,
            label: l10n.navCloseMenu,
            onPressed: () {},
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_iconColor(tester), colors.deep);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(TfIconButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, colors.surface);
      expect(_iconColor(tester), colors.primary);
    });

    testWidgets('onBrand: ikon onBrand; hover zemin glass; odak onBrand', (
      tester,
    ) async {
      await tester.pumpApp(
        ColoredBox(
          color: colors.brandDark,
          child: Center(
            child: TfIconButton(
              icon: TfIcons.menu,
              label: l10n.navOpenMenu,
              onBrand: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_iconColor(tester), colors.onBrand);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(TfIconButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, colors.glass);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_side(tester).color, colors.onBrand);
      expect(_side(tester).width, TfSizes.focusRing);
    });

    testWidgets(
      'outlined (onBrand): saydam zemin, bandLineStrong çerçeve; hover '
      'zemin bandLine; odak onBrand',
      (tester) async {
        await tester.pumpApp(
          ColoredBox(
            color: colors.brandDark,
            child: Center(
              child: TfIconButton(
                icon: TfIcons.close,
                label: l10n.navCloseMenu,
                onBrand: true,
                variant: TfIconButtonVariant.outlined,
                onPressed: () {},
              ),
            ),
          ),
        );

        expect(_surface(tester).color, Colors.transparent);
        expect(_side(tester).color, colors.bandLineStrong);
        expect(_side(tester).width, TfSizes.borderThin);
        expect(_iconColor(tester), colors.onBrand);

        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await mouse.addPointer(
          location: tester.getCenter(find.byType(TfIconButton)),
        );
        addTearDown(mouse.removePointer);
        await tester.pumpAndSettle();
        expect(_surface(tester).color, colors.bandLine);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_side(tester).color, colors.onBrand);
        expect(_side(tester).width, TfSizes.focusRing);
      },
    );

    testWidgets('tinted (onBrand): zemin bandHover; hover zemin bandLine', (
      tester,
    ) async {
      await tester.pumpApp(
        ColoredBox(
          color: colors.brandDark,
          child: Center(
            child: TfIconButton(
              icon: TfIcons.menu,
              label: l10n.navOpenMenu,
              onBrand: true,
              variant: TfIconButtonVariant.tinted,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(_surface(tester).color, colors.bandHover);
      expect(_side(tester).color, colors.bandLineStrong);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(TfIconButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, colors.bandLine);
      expect(_iconColor(tester), colors.onBrand);
    });

    testWidgets('outlined (açık zemin): borderLight çerçeve, ikon deep; '
        'hover zemin primaryTint', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.close,
            label: l10n.navCloseMenu,
            variant: TfIconButtonVariant.outlined,
            onPressed: () {},
          ),
        ),
      );

      expect(_side(tester).color, colors.borderLight);
      expect(_iconColor(tester), colors.deep);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(TfIconButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, colors.primaryTint);
    });

    testWidgets('onBrand devre dışı: ikon onBrandSubtle, zemin saydam', (
      tester,
    ) async {
      await tester.pumpApp(
        ColoredBox(
          color: colors.brandDark,
          child: Center(
            child: TfIconButton(
              icon: TfIcons.menu,
              label: l10n.navOpenMenu,
              onBrand: true,
              variant: TfIconButtonVariant.tinted,
              onPressed: null,
            ),
          ),
        ),
      );

      expect(_surface(tester).color, Colors.transparent);
      expect(_iconColor(tester), colors.onBrandSubtle);
    });

    testWidgets('320 px genişlikte taşma yok', (tester) async {
      await tester.pumpApp(
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TfIconButton(
                icon: TfIcons.close,
                label: l10n.navCloseMenu,
                onPressed: () {},
              ),
              TfIconButton(
                icon: TfIcons.menu,
                label: l10n.navOpenMenu,
                onBrand: true,
                onPressed: () {},
              ),
              TfIconButton(
                icon: TfIcons.arrowForward,
                label: l10n.navProjects,
                variant: TfIconButtonVariant.outlined,
                onPressed: () {},
              ),
            ],
          ),
        ),
        size: TfTestSizes.mobile,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('TfIconButton, karo (tile)', () {
    /// Karonun görünen kutusu.
    AnimatedContainer tileBox(WidgetTester tester) =>
        tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byType(TfIconButton),
            matching: find.byType(AnimatedContainer),
          ),
        );

    BoxDecoration tileDecoration(WidgetTester tester) =>
        tileBox(tester).decoration! as BoxDecoration;

    Widget onDark(Widget child) => ColoredBox(
      color: colors.bandDeep,
      child: Center(child: child),
    );

    testWidgets('etiket ekran okuyucuya ve ipucuna gider; buton, etkin', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(
        onDark(
          TfIconButton(
            icon: TfIcons.instagram,
            label: l10n.navSocials,
            tile: true,
            onPressed: () {},
          ),
        ),
      );

      // Karo ipucunu ekran okuyucuya ayrıca vermez (etiket zaten okunur).
      expect(
        find.byWidgetPredicate(
          (w) => w is Tooltip && w.message == l10n.navSocials,
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.byType(TfIconButton)),
        isSemantics(
          label: l10n.navSocials,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('sınırsız genişlikte kenar socialTile; ikon socialTileIcon', (
      tester,
    ) async {
      await tester.pumpApp(
        onDark(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TfIconButton(
                icon: TfIcons.youtube,
                label: l10n.navSocials,
                tile: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(AnimatedContainer)).width,
        TfSizes.socialTile,
      );
      expect(
        tester.widget<TfIcon>(find.byType(TfIcon)).size,
        TfSizes.socialTileIcon,
      );
    });

    testWidgets('dar alanda küçülür ama tapTarget altına inmez', (
      tester,
    ) async {
      await tester.pumpApp(
        onDark(
          SizedBox(
            width: TfSizes.tapTarget / 2,
            child: TfIconButton(
              icon: TfIcons.youtube,
              label: l10n.navSocials,
              tile: true,
              tileSize: TfSizes.iconSm,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(
        tileBox(tester).constraints?.maxWidth,
        TfSizes.tapTarget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('varsayılan: bandFill zemin, bandLineStrong kenarlık; hover '
        'primary zemin, yükselir ve ışır', (tester) async {
      await tester.pumpApp(
        onDark(
          TfIconButton(
            icon: TfIcons.linkedin,
            label: l10n.navSocials,
            tile: true,
            onPressed: () {},
          ),
        ),
      );

      var decoration = tileDecoration(tester);
      expect(decoration.color, colors.bandFill);
      expect((decoration.border! as Border).top.color, colors.bandLineStrong);
      expect(decoration.boxShadow, isNull);
      expect(tester.widget<TfIcon>(find.byType(TfIcon)).color, colors.onBrand);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(TfIconButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      decoration = tileDecoration(tester);
      expect(decoration.color, colors.primary);
      expect(decoration.boxShadow, TfShadows.socialTileHover);
      expect(
        tileBox(tester).transform!.getTranslation().y,
        -TfSizes.cardLift,
      );
    });

    testWidgets('Tab ile odaklanır (onBrand çerçeve), Enter / Space ve web '
        'Enter niyeti çalıştırır', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        onDark(
          TfIconButton(
            icon: TfIcons.whatsapp,
            label: l10n.navSocials,
            tile: true,
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final border = tileDecoration(tester).border! as Border;
      expect(border.top.color, colors.onBrand);
      expect(border.top.width, TfSizes.focusRing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      Actions.maybeInvoke(
        primaryFocus!.context!,
        const ButtonActivateIntent(),
      );
      await tester.pump();

      await tester.tap(find.byType(TfIconButton));
      expect(taps, 4);
    });

    testWidgets('devre dışı: basılamaz, odaklanmaz; soluk ikon ve kenarlık', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(
        onDark(
          TfIconButton(
            icon: TfIcons.nsosyal,
            label: l10n.navSocials,
            tile: true,
            onPressed: null,
          ),
        ),
      );

      final decoration = tileDecoration(tester);
      expect(decoration.color, Colors.transparent);
      expect((decoration.border! as Border).top.color, colors.bandLine);
      expect(
        tester.widget<TfIcon>(find.byType(TfIcon)).color,
        colors.onBrandSubtle,
      );
      expect(
        tester.getSemantics(find.byType(TfIconButton)),
        isSemantics(
          label: l10n.navSocials,
          isButton: true,
          hasEnabledState: true,
        ),
      );
      semantics.dispose();
    });

    for (final size in TfTestSizes.all) {
      testWidgets('beş karo yan yana taşmaz: ${size.width.toInt()} px', (
        tester,
      ) async {
        await tester.pumpApp(
          onDark(
            Padding(
              padding: TfInsets.all16,
              child: Row(
                children: [
                  for (final icon in [
                    TfIcons.instagram,
                    TfIcons.whatsapp,
                    TfIcons.youtube,
                    TfIcons.linkedin,
                    TfIcons.nsosyal,
                  ])
                    Flexible(
                      child: Padding(
                        padding: TfInsets.all8,
                        child: TfIconButton(
                          icon: icon,
                          label: l10n.navSocials,
                          tile: true,
                          onPressed: () {},
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          size: size,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
