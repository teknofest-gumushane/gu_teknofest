import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/icon/tf_icon.dart';
import 'package:gu_teknofest/product/icon/tf_icons.dart';

import '../../helpers/pump_app.dart';

const _svgIcons = <String, TfIconData>{
  'instagram': TfIcons.instagram,
  'whatsapp': TfIcons.whatsapp,
  'youtube': TfIcons.youtube,
  'linkedin': TfIcons.linkedin,
  'nsosyal': TfIcons.nsosyal,
};

void main() {
  group('TfIcons SVG kayıtları', () {
    for (final entry in _svgIcons.entries) {
      test('${entry.key} SVG dosyası diskte vardır', () {
        final icon = entry.value;
        expect(icon, isA<TfSvgIconData>());
        final asset = (icon as TfSvgIconData).asset;
        expect(File(asset).existsSync(), isTrue, reason: '$asset bulunamadı');
      });

      testWidgets('${entry.key} SVG ikonu TfIcon ile hatasız çizilir', (
        tester,
      ) async {
        await tester.pumpApp(Center(child: TfIcon(entry.value)));
        expect(find.byType(TfIcon), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
