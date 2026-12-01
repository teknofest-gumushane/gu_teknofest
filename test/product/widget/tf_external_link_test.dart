import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_colors.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_external_link.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

final Uri _sampleUri = Uri.parse('https://example.com/kulup');
const _sampleLabel = 'ornek@example.com';

Material _surface(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(of: find.byType(TextButton), matching: find.byType(Material))
      .first,
);

BorderSide _side(WidgetTester tester) =>
    (_surface(tester).shape! as OutlinedBorder).side;

void main() {
  late AppLocalizations l10n;
  const colors = TfColors.light;

  setUpAll(() async => l10n = await loadL10n());

  group('TfExternalLink', () {
    testWidgets('etiket ve verildiyse ikon görünür', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfExternalLink(
            label: _sampleLabel,
            uri: _sampleUri,
            icon: TfIcons.email,
            onOpen: (_) async => true,
          ),
        ),
      );

      expect(find.text(_sampleLabel), findsOneWidget);
      expect(find.byType(TfIcon), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(_sampleLabel)).style?.color,
        colors.primary,
      );

      await tester.pumpApp(
        Center(
          child: TfExternalLink(
            label: _sampleLabel,
            uri: _sampleUri,
            onOpen: (_) async => true,
          ),
        ),
      );

      expect(find.text(_sampleLabel), findsOneWidget);
      expect(find.byType(TfIcon), findsNothing);
    });

    testWidgets('basınca onOpen verilen uri ile bir kez çağrılır', (
      tester,
    ) async {
      final opened = <Uri>[];

      await tester.pumpApp(
        Scaffold(
          body: Center(
            child: TfExternalLink(
              label: _sampleLabel,
              uri: _sampleUri,
              onOpen: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TfExternalLink));
      await tester.pumpAndSettle();

      expect(opened, [_sampleUri]);
    });

    testWidgets('onOpen false dönerse linkOpenFailed bildirimi görünür', (
      tester,
    ) async {
      await tester.pumpApp(
        Scaffold(
          body: Center(
            child: TfExternalLink(
              label: _sampleLabel,
              uri: _sampleUri,
              onOpen: (_) async => false,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TfExternalLink));
      await tester.pumpAndSettle();
      expect(find.text(l10n.linkOpenFailed), findsOneWidget);
    });

    testWidgets('onOpen true dönerse bildirim görünmez', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: Center(
            child: TfExternalLink(
              label: _sampleLabel,
              uri: _sampleUri,
              onOpen: (_) async => true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TfExternalLink));
      await tester.pumpAndSettle();
      expect(find.text(l10n.linkOpenFailed), findsNothing);
    });

    testWidgets(
      'Tab ile odaklanır, odak çerçevesi görünür, Enter ve Space ile açılır',
      (tester) async {
        final opened = <Uri>[];

        await tester.pumpApp(
          Scaffold(
            body: Center(
              child: TfExternalLink(
                label: _sampleLabel,
                uri: _sampleUri,
                onOpen: (uri) async {
                  opened.add(uri);
                  return true;
                },
              ),
            ),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(_side(tester).color, colors.deep);
        expect(_side(tester).width, TfSizes.focusRing);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(opened, [_sampleUri]);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(opened, [_sampleUri, _sampleUri]);
      },
    );

    testWidgets('üzerine gelince altı çizilir', (tester) async {
      await tester.pumpApp(
        Center(
          child: TfExternalLink(
            label: _sampleLabel,
            uri: _sampleUri,
            onOpen: (_) async => true,
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      await gesture.moveTo(tester.getCenter(find.byType(TfExternalLink)));
      await tester.pumpAndSettle();

      final textElement = tester.element(find.text(_sampleLabel));
      expect(
        DefaultTextStyle.of(textElement).style.decoration,
        TextDecoration.underline,
      );
    });

    testWidgets('Semantics bağlantı olarak bildirir', (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpApp(
        Center(
          child: TfExternalLink(
            label: _sampleLabel,
            uri: _sampleUri,
            onOpen: (_) async => true,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(TfExternalLink)),
        isSemantics(
          label: _sampleLabel,
          isLink: true,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );

      semantics.dispose();
    });

    testWidgets('onBrand true iken yazı ve odak rengi onBrand olur', (
      tester,
    ) async {
      await tester.pumpApp(
        ColoredBox(
          color: colors.brandPurple,
          child: Center(
            child: TfExternalLink(
              label: _sampleLabel,
              uri: _sampleUri,
              icon: TfIcons.email,
              onBrand: true,
              onOpen: (_) async => true,
            ),
          ),
        ),
      );

      expect(
        tester.widget<Text>(find.text(_sampleLabel)).style?.color,
        colors.onBrand,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_side(tester).color, colors.onBrand);
      expect(_side(tester).width, TfSizes.focusRing);
    });

    testWidgets('320 px genişlikte uzun etiket taşmaz', (tester) async {
      const longLabel =
          'cok.uzun.iletisim.adresi.gumushane.universitesi.teknofest@example.com';

      await tester.pumpApp(
        Center(
          child: TfExternalLink(
            label: longLabel,
            uri: _sampleUri,
            icon: TfIcons.email,
            onOpen: (_) async => true,
          ),
        ),
        size: TfTestSizes.mobile,
      );

      expect(find.text(longLabel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
