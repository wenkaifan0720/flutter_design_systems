import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A mouse drags a row from anywhere on it, as in a list on a Mac or an iPad.
void main() {
  for (final desk in [true, false]) {
    testWidgets('with ${desk ? "a Mac's" : "an iPad's"} sizes', (t) async {
      final items = ['x', 'y', 'z'], taps = <String>[];
      final list = StatefulBuilder(
        builder: (context, setState) => ListView(
          children: [
            GlassReorderableSection<String>(
              items: items,
              labelOf: (s) => s,
              onReorder: (from, to) =>
                  setState(() => items.insert(to, items.removeAt(from))),
              itemBuilder: (context, s, grabber) => GlassListRow(
                title: Text('row $s'),
                trailing: grabber,
                onTap: () => taps.add(s),
              ),
            ),
          ],
        ),
      );
      await t.pumpWidget(
        GlassApp(
          home: desk
              ? GlassSizes.desktop(child: list)
              : GlassSizes.touch(child: list),
        ),
      );
      final from = t.getCenter(find.text('row x')),
          way = t.getCenter(find.text('row z')) - from;
      Future<void> drag(Offset by) async {
        final mouse = await t.startGesture(from, kind: PointerDeviceKind.mouse);
        await t.pump(const Duration(milliseconds: 30));
        for (var i = 0; i < 10; i++) {
          await mouse.moveBy(by / 10);
          await t.pump(const Duration(milliseconds: 16));
        }
        await mouse.up();
        await t.pumpAndSettle();
      }

      await drag(way + const Offset(0, 6));
      expect(items, ['y', 'z', 'x']);
      expect(taps, isEmpty);
      await drag(const Offset(0, 3));
      expect(items, ['y', 'z', 'x']);
      expect(taps, ['y'], reason: 'a click that slips is a click');
    });
  }
}
