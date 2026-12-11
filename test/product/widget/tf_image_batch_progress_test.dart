import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/num_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:gu_teknofest/product/image/image_upload_error.dart';
import 'package:gu_teknofest/product/image/image_upload_error_x.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_icon_button.dart';
import 'package:gu_teknofest/product/widget/tf_image_batch_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

const _entries = [
  ImageBatchEntry(name: 'sirada.png'),
  ImageBatchEntry(
    name: 'yukleniyor.jpg',
    status: ImageBatchStatus.uploading,
    progress: 0.5,
  ),
  ImageBatchEntry(
    name: 'yuklendi.webp',
    status: ImageBatchStatus.done,
    progress: 1,
    path: 'gallery/g1/20261001T100001Z_0000000000000001.webp',
  ),
  ImageBatchEntry(
    name: 'cok-uzun-bir-dosya-adi-ornegi-ile-tasma-denemesi-yapiliyor.png',
    status: ImageBatchStatus.failed,
    error: ImageUploadError.unauthorized,
  ),
];

Widget _wrap(Widget child) => Scaffold(
  body: SingleChildScrollView(padding: TfInsets.all16, child: child),
);

Finder _icon(TfIconData icon) =>
    find.byWidgetPredicate((w) => w is TfIcon && w.icon == icon);

void main() {
  late AppLocalizations l10n;

  setUpAll(() async => l10n = await loadL10n());

  testWidgets('dört satır durumu gösterilir', (tester) async {
    await tester.pumpApp(_wrap(const TfImageBatchProgress(entries: _entries)));

    expect(find.text('sirada.png'), findsOneWidget);
    expect(find.text(l10n.imageBatchPending), findsOneWidget);
    expect(find.text(l10n.imageUploadProgress(0.5.trPercent)), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(_icon(TfIcons.check), findsOneWidget);
    expect(find.text(l10n.imageBatchDone), findsOneWidget);
    expect(_icon(TfIcons.error), findsOneWidget);
    expect(
      find.text(ImageUploadError.unauthorized.message(l10n)),
      findsOneWidget,
    );
  });

  testWidgets('onClose verilirse kapatma düğmesi çalışır', (tester) async {
    var closed = 0;
    await tester.pumpApp(
      _wrap(TfImageBatchProgress(entries: _entries, onClose: () => closed++)),
    );

    final close = find.byWidgetPredicate(
      (w) => w is TfIconButton && w.label == l10n.commonClose,
    );
    expect(close, findsOneWidget);
    await tester.tap(close);
    await tester.pump();

    expect(closed, 1);
  });

  testWidgets('onClose yoksa kapatma düğmesi yok', (tester) async {
    await tester.pumpApp(_wrap(const TfImageBatchProgress(entries: _entries)));

    expect(find.byType(TfIconButton), findsNothing);
  });

  testWidgets('liste canlı bölge içinde', (tester) async {
    await tester.pumpApp(_wrap(const TfImageBatchProgress(entries: _entries)));

    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.liveRegion ?? false),
      ),
      findsOneWidget,
    );
  });

  testWidgets('320 px taşma yok', (tester) async {
    await tester.pumpApp(
      _wrap(TfImageBatchProgress(entries: _entries, onClose: () {})),
      size: TfTestSizes.mobile,
    );

    expect(tester.takeException(), isNull);
  });
}
