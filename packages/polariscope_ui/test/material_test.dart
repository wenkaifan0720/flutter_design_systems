// The material's model: loads rise and relax, Reduce Motion settles at
// once, and the Michel-Levy table starts black.
// ignore_for_file: implementation_imports
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/src/material/lut.dart';
import 'package:polariscope_ui/src/material/stress.dart';

class _Vsync implements TickerProvider {
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}

void main() {
  testWidgets('a load rises while held and relaxes after', (tester) async {
    final s = PolariscopeStress(vsync: _Vsync());
    addTearDown(s.dispose);
    s.press(#a, const Offset(10, 10), force: 1, core: 12);
    expect(s.isMoving, isTrue);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(s.loads.single.force, closeTo(1, 0.01));
    s.release(#a);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(s.loads, isEmpty);
    expect(s.isMoving, isFalse);
  });

  testWidgets('with Reduce Motion a load arrives and leaves at once', (
    tester,
  ) async {
    final s = PolariscopeStress(vsync: _Vsync())..reduceMotion = true;
    addTearDown(s.dispose);
    s.press(#a, const Offset(10, 10), force: 1, core: 12);
    expect(s.isMoving, isFalse);
    expect(s.loads.single.force, 1);
    s.release(#a);
    expect(s.loads, isEmpty);
  });

  test('the table is black at no retardation and light further on', () {
    final rgba = MichelLevyTable.instance.rgba();
    expect(rgba.length, kPolariscopeLutWidth * kPolariscopeLutRows * 4);
    expect(rgba[0] + rgba[1] + rgba[2], lessThan(6));
    final mid = (kPolariscopeLutWidth ~/ 8) * 4;
    expect(rgba[mid] + rgba[mid + 1] + rgba[mid + 2], greaterThan(300));
  });
}
