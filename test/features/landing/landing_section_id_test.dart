import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/landing/view/landing_section_id.dart';

void main() {
  group('LandingSectionId.number', () {
    test('menü sırasıyla 1, 2, 3… verir; giriş 0', () {
      expect(
        LandingSectionId.menu.map((id) => id.number).toList(),
        [for (var i = 1; i <= LandingSectionId.menu.length; i++) i],
      );
      expect(LandingSectionId.about.number, 1);
      expect(LandingSectionId.socials.number, 6);
      expect(LandingSectionId.hero.number, 0);
    });
  });
}
