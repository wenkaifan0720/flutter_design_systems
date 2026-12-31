// A tap on a wheel's row turns to it, on its words or beside them, with a finger or a mouse.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() {
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('a wheel turns to the row under a ${kind.name}', (
      tester,
    ) async {
      var chosen = 5;
      await tester.pumpWidget(
        GlassApp(
          home: Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, set) => GlassPicker(
                  items: [for (var i = 0; i < 20; i++) 'Item $i'],
                  value: chosen,
                  onChanged: (i) => set(() => chosen = i),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final wheel = tester.getRect(find.byType(GlassPicker));
      for (final (name, wanted) in [
        ('Item 6', 6),
        ('Item 8', 8),
        ('Item 7', 7),
      ]) {
        final row = tester.getRect(find.text(name));
        final beside = Offset(wheel.left + 40, row.center.dy);
        expect(row.contains(beside), isFalse);
        await tester.tapAt(beside, kind: kind);
        await tester.pumpAndSettle();
        expect(chosen, wanted, reason: 'a tap beside $name');
      }
    });
  }
}
