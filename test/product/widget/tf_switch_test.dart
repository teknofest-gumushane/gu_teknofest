import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/widget/tf_switch.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('satıra dokunmak ve Space anahtarı değiştirir', (tester) async {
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
    await tester.tap(find.text('Silinenleri göster'));
    expect(value, isTrue);

    tester
        .widget<FocusableActionDetector>(
          find.byKey(const ValueKey('tfSwitchFocus')),
        )
        .focusNode!
        .requestFocus();
    await tester.pump();
    final actionContext = tester.element(find.text('Silinenleri göster'));
    Actions.maybeInvoke(
      actionContext,
      const ButtonActivateIntent(),
    );
    expect(value, isFalse);
    await tester.pump();
    Actions.maybeInvoke(
      tester.element(find.text('Silinenleri göster')),
      const ActivateIntent(),
    );
    expect(value, isTrue);
  });

  testWidgets('devre dışı anahtar değişmez', (tester) async {
    await tester.pumpApp(
      const TfSwitch(label: 'Başvurular açık', value: false, onChanged: null),
    );
    await tester.tap(find.text('Başvurular açık'));
    expect(tester.takeException(), isNull);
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
