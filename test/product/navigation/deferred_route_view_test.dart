import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/navigation/deferred_route_view.dart';
import 'package:gu_teknofest/product/widget/tf_error_state.dart';
import 'package:gu_teknofest/product/widget/tf_loading_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('yükleme sürerken TfLoadingState, tamamlanınca builder çizilir', (
    tester,
  ) async {
    final completer = Completer<void>();

    await tester.pumpApp(
      DeferredRouteView(
        load: () => completer.future,
        builder: (_) => const Text('Yuklendi'),
      ),
      settle: false,
    );

    expect(find.byType(TfLoadingState), findsOneWidget);
    expect(find.text('Yuklendi'), findsNothing);

    completer.complete();
    await tester.pumpAndSettle();

    expect(find.byType(TfLoadingState), findsNothing);
    expect(find.text('Yuklendi'), findsOneWidget);
  });

  testWidgets(
    'yükleme hata verirse TfErrorState görünür ve Tekrar dene yükler',
    (
      tester,
    ) async {
      final l10n = await loadL10n();
      var attempt = 0;

      Future<void> load() async {
        attempt++;
        if (attempt == 1) {
          throw Exception('ag hatasi');
        }
      }

      await tester.pumpApp(
        DeferredRouteView(
          load: load,
          builder: (_) => const Text('Hazir'),
        ),
      );

      expect(find.byType(TfErrorState), findsOneWidget);
      expect(find.text('Hazir'), findsNothing);

      await tester.tap(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(attempt, 2);
      expect(find.byType(TfErrorState), findsNothing);
      expect(find.text('Hazir'), findsOneWidget);
    },
  );
}
