// RawDensity takes any number of steps and holds no floor of its own (least
// 0); a caller passes its floor.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test('a height goes as low as its steps take it, never under 0', () {
    expect(RawDensity.compact.height(20), 12);
    expect(RawDensity.compact.height(6), 0);
    expect(RawDensity.compact.height(20, least: 16), 16);
  });

  test('padding goes as tight as its steps take it, never under 0', () {
    const tight = RawDensity.compact;
    expect(
      tight.padding(const EdgeInsets.symmetric(horizontal: 3, vertical: 1)),
      EdgeInsets.zero,
    );
    expect(
      tight.padding(const EdgeInsets.symmetric(horizontal: 6, vertical: 4)),
      const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
    );
    expect(
      tight.padding(const EdgeInsets.symmetric(horizontal: 3), least: 4),
      const EdgeInsets.symmetric(horizontal: 3),
    );
  });

  test('steps past four are drawn', () {
    const roomy = RawDensity(horizontal: 6, vertical: 6);
    expect(roomy.height(40), 64);
    expect(
      roomy.padding(const EdgeInsets.symmetric(horizontal: 8)),
      const EdgeInsets.fromLTRB(20, 6, 20, 6),
    );
    expect(const RawDensity(vertical: -12).height(40), 0);
  });
}
