import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/product/extension/num_x.dart';

void main() {
  group('TfNumX.trPercent', () {
    test('0.45 → %45', () => expect(0.45.trPercent, '%45'));
    test('0 → %0', () => expect(0.0.trPercent, '%0'));
    test('1 → %100', () => expect(1.0.trPercent, '%100'));
  });
}
