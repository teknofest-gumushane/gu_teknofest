import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/shell/view/admin_page_frame.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/tf_test_sizes.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  testWidgets('başlık header semantiği taşır', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpApp(
        Scaffold(
          body: AdminPageFrame(
            title: l10n.adminNavEvents,
            child: const SizedBox.shrink(),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text(l10n.adminNavEvents)),
        isSemantics(isHeader: true, label: l10n.adminNavEvents),
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('320 px genişlikte actions başlığın altına iner ve taşma olmaz', (
    tester,
  ) async {
    await tester.pumpApp(
      Scaffold(
        body: AdminPageFrame(
          title: l10n.adminNavEvents,
          actions: [
            TfButton(label: l10n.adminNavProjects, onPressed: () {}),
          ],
          child: const SizedBox.shrink(),
        ),
      ),
      size: TfTestSizes.mobile,
    );

    expect(tester.takeException(), isNull);
    final titleRect = tester.getRect(find.text(l10n.adminNavEvents));
    final actionRect = tester.getRect(find.text(l10n.adminNavProjects));
    expect(actionRect.top, greaterThanOrEqualTo(titleRect.bottom));
  });

  testWidgets('1024 px genişlikte actions başlığın sağında yer alır', (
    tester,
  ) async {
    await tester.pumpApp(
      Scaffold(
        body: AdminPageFrame(
          title: l10n.adminNavEvents,
          actions: [
            TfButton(label: l10n.adminNavProjects, onPressed: () {}),
          ],
          child: const SizedBox.shrink(),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final titleRect = tester.getRect(find.text(l10n.adminNavEvents));
    final actionRect = tester.getRect(find.text(l10n.adminNavProjects));
    expect(actionRect.left, greaterThan(titleRect.left));
  });
}
