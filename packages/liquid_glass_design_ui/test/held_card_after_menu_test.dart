import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The rows of a context menu may go and come, such as while several cards are picked. A finger still lifts the card then: it was gone while
// the finger rested on it.
void main() {
  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    testWidgets('a card is there while it is held, after its menu was away', (
      t,
    ) async {
      var opened = false;
      const card = SizedBox.square(key: ValueKey('card'), dimension: 80);
      final rows = [GlassMenuItem(label: 'Copy', onPressed: () {})];
      for (final items in [rows, const <GlassMenuItem>[], rows]) {
        await t.pumpWidget(
          GlassApp(
            home: Center(
              child: GlassContextMenu(items: items, child: card),
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      final finger = await t.startGesture(t.getCenter(find.byWidget(card)));
      for (var i = 0; i < 60 && !opened; i++) {
        await t.pump(const Duration(milliseconds: 16));
        opened = find.text('Copy').evaluate().isNotEmpty;
        expect(find.byWidget(card), findsWidgets, reason: 'picture $i');
      }
      expect(opened, isTrue);
      await finger.up();
      await t.pumpAndSettle();
    }, variant: TargetPlatformVariant.only(platform));
  }
}
