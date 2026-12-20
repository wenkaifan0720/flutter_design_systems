// A chosen row is printed in the key ink, its words in the print's light
// ink. A flat key at its end (the row's menu) stands clear on the print, so
// its glyph takes that light ink too, at rest, under the pointer and
// pressed: in the plastic's own ink it was dark on the dark print.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final day in [true, false]) {
    testWidgets("a chosen row's end key reads on its print "
        "(${day ? 'day' : 'night'})", (tester) async {
      await tester.pumpWidget(
        host(
          day: day,
          SizedBox(
            width: 360,
            child: PolariscopeListTile(
              title: const Text('Proof the map'),
              selected: true,
              onTap: () {},
              trailing: PolariscopeIconButton(
                icon: const PolariscopeIcon(PolariscopeIcons.more),
                semanticLabel: 'Actions',
                flat: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final glyph = find.byType(PolariscopeIcon);
      final print = PolariscopeTheme.of(tester.element(glyph)).colors.key;
      Color ink() => IconTheme.of(tester.element(glyph)).color!;
      expect(contrast(ink(), print), greaterThanOrEqualTo(3), reason: 'rest');

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(glyph));
      await tester.pumpAndSettle();
      expect(contrast(ink(), print), greaterThanOrEqualTo(3), reason: 'hover');

      final press = await tester.startGesture(tester.getCenter(glyph));
      await tester.pump(const Duration(milliseconds: 200));
      expect(contrast(ink(), print), greaterThanOrEqualTo(3), reason: 'press');
      await press.up();
      await mouse.removePointer();
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a flat key off a print keeps the plastic ink', (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeListTile(
          title: const Text('Proof the map'),
          onTap: () {},
          trailing: PolariscopeIconButton(
            icon: const PolariscopeIcon(PolariscopeIcons.more),
            semanticLabel: 'Actions',
            flat: true,
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final glyph = find.byType(PolariscopeIcon);
    expect(
      IconTheme.of(tester.element(glyph)).color,
      PolariscopeTheme.of(tester.element(glyph)).colors.ink,
    );
  });
}
