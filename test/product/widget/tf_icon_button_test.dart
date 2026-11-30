import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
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
          color: colors.brandPurple,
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

    testWidgets('filled: zemin primary, ikon onBrand; hover zemin accent', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.arrowForward,
            label: l10n.navProjects,
            filled: true,
            onPressed: () {},
          ),
        ),
      );

      expect(_surface(tester).color, colors.primary);
      expect(_iconColor(tester), colors.onBrand);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(TfIconButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();

      expect(_surface(tester).color, colors.accent);
      expect(_iconColor(tester), colors.onBrand);
    });

    testWidgets('filled devre dışı: ikon textSubtle, zemin divider', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: TfIconButton(
            icon: TfIcons.arrowForward,
            label: l10n.navProjects,
            filled: true,
            onPressed: null,
          ),
        ),
      );

      expect(_surface(tester).color, colors.divider);
      expect(_iconColor(tester), colors.textSubtle);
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
                filled: true,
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
}
