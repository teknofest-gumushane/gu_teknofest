import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/extension/build_context_x.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

bool _switchHasFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<TfSwitch>() !=
    null;

Future<ValueGetter<bool>> _pumpToggleable(WidgetTester tester) async {
  var value = false;
  await tester.pumpApp(
    StatefulBuilder(
      builder: (context, setState) => TfSwitch(
        label: 'Silinenleri göster',
        value: value,
        onChanged: (next) => setState(() => value = next),
      ),
    ),
  );
  return () => value;
}

void main() {
  testWidgets('satıra dokunmak değeri değiştirir', (tester) async {
    final value = await _pumpToggleable(tester);
    await tester.tap(find.text('Silinenleri göster'));
    await tester.pump();
    expect(value(), isTrue);
  });

  testWidgets('Tab ile odaklanır; Space ve Enter değiştirir', (tester) async {
    final value = await _pumpToggleable(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_switchHasFocus(), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(value(), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(value(), isFalse);
  });

  testWidgets('klavye odağında odak çerçevesi görünür', (tester) async {
    await _pumpToggleable(tester);
    BoxBorder? border() =>
        (tester
                    .widget<AnimatedContainer>(
                      find.descendant(
                        of: find.byType(TfSwitch),
                        matching: find.byType(AnimatedContainer),
                      ),
                    )
                    .decoration
                as BoxDecoration?)
            ?.border;
    expect(border(), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect((border()! as Border).top.width, TfSizes.focusRing);
  });

  testWidgets('Semantics: etiket bir kez, toggled ve enabled', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpToggleable(tester);
    expect(
      tester.getSemantics(find.byType(TfSwitch)),
      isSemantics(
        label: 'Silinenleri göster',
        hasToggledState: true,
        isToggled: false,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );

    await tester.tap(find.text('Silinenleri göster'));
    await tester.pump();
    expect(
      tester.getSemantics(find.byType(TfSwitch)),
      isSemantics(label: 'Silinenleri göster', isToggled: true),
    );
    handle.dispose();
  });

  testWidgets('devre dışı: Tab ile odaklanmaz, soluk görünür, '
      'Semantics enabled false', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      const TfSwitch(label: 'Başvurular açık', value: false, onChanged: null),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_switchHasFocus(), isFalse);

    final colors = tester.element(find.byType(TfSwitch)).tf.colors;
    expect(
      tester.widget<Text>(find.text('Başvurular açık')).style?.color,
      colors.textSubtle,
    );
    expect(
      tester.getSemantics(find.byType(TfSwitch)),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    handle.dispose();
  });

  testWidgets("anahtar renkleri primary ve border token'larıdır", (
    tester,
  ) async {
    await _pumpToggleable(tester);
    final colors = tester.element(find.byType(TfSwitch)).tf.colors;
    final material = tester.widget<Switch>(find.byType(Switch));
    expect(material.activeTrackColor, colors.primary);
    expect(material.inactiveTrackColor, colors.border);
  });

  for (final width in [320.0, 768.0, 1024.0, 1440.0]) {
    testWidgets('uzun etiketle taşma yok — $width', (tester) async {
      await tester.pumpApp(
        const TfSwitch(
          label: 'Başvuruların başvuru döneminde açık olduğunu göster',
          description: 'Yönetim panelinde başvuruların görünürlüğü',
          value: true,
          onChanged: null,
        ),
        size: Size(width, 640),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
