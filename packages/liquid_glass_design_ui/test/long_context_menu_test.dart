import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A context menu with more rows than fit opens at its top, wherever its check is, and is 520 points high at most, held or by the second
// button: SwiftUI's with 24 rows on an iPad and an iPhone (27.2).
void main() {
  for (final (name, size, kind) in [
    ('an iPhone', const Size(402, 874), PointerDeviceKind.touch),
    ('an iPad', const Size(834, 1210), PointerDeviceKind.touch),
    (
      'an iPad, by the second button',
      const Size(834, 1210),
      PointerDeviceKind.mouse,
    ),
  ]) {
    testWidgets('a long one on $name', (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      var chosen = -1;
      await t.pumpWidget(
        GlassApp(
          home: Center(
            child: GlassContextMenu(
              items: [
                for (var i = 0; i < 24; i++)
                  GlassMenuItem(
                    label: 'Row $i',
                    checked: i == 17,
                    onPressed: () => chosen = i,
                  ),
              ],
              child: const SizedBox(
                width: 113,
                height: 68,
                child: Text('Hold'),
              ),
            ),
          ),
        ),
      );
      final at = t.getCenter(find.byType(GlassContextMenu));
      final hand = await t.startGesture(
        at,
        kind: kind,
        buttons: kind == PointerDeviceKind.mouse
            ? kSecondaryButton
            : kPrimaryButton,
      );
      await t.pump(const Duration(milliseconds: 800));
      await hand.up();
      await t.pumpAndSettle();
      final rows = find.byType(GlassRows),
          list = Scrollable.of(rows.evaluate().single).position,
          menu = t.getRect(
            find.ancestor(of: rows, matching: find.byType(Scrollable)).first,
          );
      expect((list.viewportDimension, list.pixels), (520, 0));
      if (kind == PointerDeviceKind.mouse) expect(menu.topLeft, at);
      // The rows past its foot scroll into sight.
      list.jumpTo(list.maxScrollExtent);
      await t.pumpAndSettle();
      await t.tap(find.text('Row 23'));
      await t.pumpAndSettle();
      expect(chosen, 23);
    });
  }
}
