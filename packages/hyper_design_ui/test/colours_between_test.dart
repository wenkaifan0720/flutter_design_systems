import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a button that turns on by a key on a picture gets no darker', (
    tester,
  ) async {
    var on = false;
    await show(
      tester,
      SizedBox(
        width: 300,
        height: 300,
        child: HyperScene(
          backdrop: const HyperBackdrop(shade: Color(0xFF4F5BA6)),
          child: StatefulBuilder(
            builder: (context, setState) => Center(
              child: HyperIconButton(
                icon: const HyperIcon(HyperIcons.home),
                semanticLabel: 'Home',
                isSelected: on,
                onPressed: () => setState(() => on = !on),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await wait(tester);
    // Beside the icon.
    final place =
        tester.getCenter(find.byType(HyperIconButton)) - const Offset(0, 15);
    Future<double> light() async =>
        colorAt(tester, await seen(tester), place).computeLuminance();
    final before = await light();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    var darkest = before;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      darkest = math.min(darkest, await light());
    }
    expect(on, isTrue);
    expect(await light(), greaterThan(before));
    expect(darkest, greaterThan(before - 0.01));
    await clear(tester);
  });
}
