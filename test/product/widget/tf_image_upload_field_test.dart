import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gu_teknofest/l10n/app_localizations.dart';
import 'package:gu_teknofest/product/extension/num_x.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';
import 'package:gu_teknofest/product/theme/tf_sizes.dart';
import 'package:gu_teknofest/product/theme/tf_spacing.dart';
import 'package:gu_teknofest/product/widget/tf_button.dart';
import 'package:gu_teknofest/product/widget/tf_image_upload_field.dart';
import 'package:gu_teknofest/product/widget/tf_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tf_data/tf_data.dart';

import '../../fakes/fake_image_file_picker.dart';
import '../../fakes/fake_image_upload_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/tf_test_sizes.dart';

const _owner = ImageOwner.project('proje-1');
const _path = 'projects/proje-1/20261001T100001Z_0000000000000001.jpg';

Widget _wrap(Widget child) => Scaffold(
  body: SingleChildScrollView(padding: TfInsets.all16, child: child),
);

TfButton _button(WidgetTester tester, String label) => tester.widget<TfButton>(
  find.byWidgetPredicate((w) => w is TfButton && w.label == label),
);

void main() {
  late AppLocalizations l10n;
  late FakeImageFilePicker picker;

  setUpAll(() async => l10n = await loadL10n());

  setUp(() async {
    await setUpTestDependencies();
    picker = FakeImageFilePicker(image: samplePng());
    await registerFakeImageFilePicker(picker);
  });

  Widget field({
    String? path,
    ValueChanged<String?>? onChanged,
    bool allowRemove = false,
    bool enabled = true,
    bool pickEnabled = true,
    bool circular = false,
  }) => TfImageUploadField(
    owner: _owner,
    path: path,
    label: l10n.navProjects,
    placeholderLabel: l10n.navProjects,
    onChanged: onChanged ?? (_) {},
    allowRemove: allowRemove,
    enabled: enabled,
    pickEnabled: pickEnabled,
    circular: circular,
  );

  testWidgets('boş: ikon, boş metni ve "Görsel seç"', (tester) async {
    await tester.pumpApp(_wrap(field()));

    expect(
      find.byWidgetPredicate(
        (w) => w is TfIcon && w.icon == TfIcons.imagePlaceholder,
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.imageUploadEmpty), findsOneWidget);
    expect(find.text(l10n.imageUploadPick), findsOneWidget);
    expect(find.text(l10n.imageUploadRemove), findsNothing);
    expect(find.byType(TfNetworkImage), findsNothing);
    expect(
      find.text(l10n.imageUploadHint(Limits.imageMaxMegabytes)),
      findsOneWidget,
    );
  });

  testWidgets('dolu: TfNetworkImage ve "Görseli değiştir"', (tester) async {
    await tester.pumpApp(_wrap(field(path: _path)));

    expect(find.byType(TfNetworkImage), findsOneWidget);
    expect(find.text(l10n.imageUploadChange), findsOneWidget);
    expect(find.text(l10n.imageUploadEmpty), findsNothing);
  });

  testWidgets('allowRemove: "Görseli kaldır" onChanged(null) çağırır', (
    tester,
  ) async {
    final changes = <String?>[];
    await tester.pumpApp(
      _wrap(field(path: _path, allowRemove: true, onChanged: changes.add)),
    );

    await tester.tap(find.text(l10n.imageUploadRemove));
    await tester.pumpAndSettle();

    expect(changes, [null]);
    expect(picker.pickCount, 0);
  });

  testWidgets('seç: onChanged sahibin klasöründe yeni yolla çağrılır', (
    tester,
  ) async {
    final changes = <String?>[];
    await tester.pumpApp(_wrap(field(onChanged: changes.add)));

    await tester.tap(find.text(l10n.imageUploadPick));
    await tester.pumpAndSettle();

    expect(picker.pickCount, 1);
    expect(changes, hasLength(1));
    expect(_owner.owns(changes.single!), isTrue);
  });

  testWidgets('yüklenirken ilerleme metni görünür, butonlar devre dışı', (
    tester,
  ) async {
    final upload = Completer<StorageResult<String>>();
    final repository = FakeImageUploadRepository()
      ..progressSteps = const [0.45]
      ..pending = upload;
    await GetIt.I.unregister<ImageUploadRepository>();
    GetIt.I.registerSingleton<ImageUploadRepository>(repository);
    await tester.pumpApp(_wrap(field(path: _path, allowRemove: true)));

    await tester.tap(find.text(l10n.imageUploadChange));
    await tester.pump();

    expect(find.text(l10n.imageUploadProgress(0.45.trPercent)), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(_button(tester, l10n.imageUploadChange).isLoading, isTrue);
    expect(_button(tester, l10n.imageUploadChange).onPressed, isNull);
    expect(_button(tester, l10n.imageUploadRemove).onPressed, isNull);

    upload.complete(const FirebaseSuccess(_path));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('GIF seçilince tür hatası gösterilir', (tester) async {
    picker.image = sampleGif();
    final changes = <String?>[];
    await tester.pumpApp(_wrap(field(onChanged: changes.add)));

    await tester.tap(find.text(l10n.imageUploadPick));
    await tester.pumpAndSettle();

    expect(find.text(l10n.imageUploadErrorInvalidType), findsOneWidget);
    expect(changes, isEmpty);
  });

  testWidgets('enabled: false → butonlar devre dışı', (tester) async {
    await tester.pumpApp(
      _wrap(field(path: _path, allowRemove: true, enabled: false)),
    );

    expect(_button(tester, l10n.imageUploadChange).onPressed, isNull);
    expect(_button(tester, l10n.imageUploadRemove).onPressed, isNull);
  });

  testWidgets('pickEnabled: false → yalnız seçme devre dışı, kaldırma açık', (
    tester,
  ) async {
    final changes = <String?>[];
    await tester.pumpApp(
      _wrap(
        field(
          path: _path,
          allowRemove: true,
          pickEnabled: false,
          onChanged: changes.add,
        ),
      ),
    );

    expect(_button(tester, l10n.imageUploadChange).onPressed, isNull);
    expect(_button(tester, l10n.imageUploadRemove).onPressed, isNotNull);

    await tester.tap(find.text(l10n.imageUploadRemove));
    await tester.pumpAndSettle();

    expect(changes, [null]);
    expect(picker.pickCount, 0);
  });

  testWidgets('Tab ile iki butona sırayla odaklanılır', (tester) async {
    await tester.pumpApp(_wrap(field(path: _path, allowRemove: true)));

    String? focusedLabel() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<TfButton>()
        ?.label;

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focusedLabel(), l10n.imageUploadChange);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focusedLabel(), l10n.imageUploadRemove);
  });

  testWidgets('circular → önizleme TfSizes.memberAvatar karesi', (
    tester,
  ) async {
    await tester.pumpApp(_wrap(field(path: _path, circular: true)));

    expect(
      tester.getSize(find.byType(TfNetworkImage)),
      const Size.square(TfSizes.memberAvatar),
    );
  });

  for (final size in TfTestSizes.all) {
    testWidgets('taşma yok — $size', (tester) async {
      picker.image = sampleGif();
      await tester.pumpApp(
        _wrap(field(path: _path, allowRemove: true)),
        size: size,
      );
      await tester.tap(find.text(l10n.imageUploadChange));
      await tester.pumpAndSettle();

      expect(find.text(l10n.imageUploadErrorInvalidType), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
