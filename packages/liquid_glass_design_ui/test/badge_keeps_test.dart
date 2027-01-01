import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// What a badge marks stays the same widget as the badge comes and goes.
void main() {
  setUpAll(loadGlass);

  const words = Key('words');

  for (final (platform, place) in [
    (TargetPlatform.iOS, GlassBadgePlace.button),
    (TargetPlatform.iOS, GlassBadgePlace.icon),
    (TargetPlatform.macOS, GlassBadgePlace.button),
    (TargetPlatform.macOS, GlassBadgePlace.icon),
  ]) {
    // [slot] is the room it is given; null lets it be as large as it likes.
    Future<void> show(
      WidgetTester t,
      int? count, {
      FocusNode? focus,
      VoidCallback? onPressed,
      Size? slot,
    }) => t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: GlassApp(
          home: Center(
            child: SizedBox.fromSize(
              size: slot,
              child: GlassBadge(
                count: count,
                place: place,
                child: GlassButton(
                  focusNode: focus,
                  onPressed: onPressed ?? () {},
                  child: const Text('Filters', key: words),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('$platform, $place: a button keeps the keyboard', (t) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await show(t, 0, focus: focus);
      focus.requestFocus();
      await t.pump();
      for (final count in [2, null, 12, 0]) {
        await show(t, count, focus: focus);
        await t.pump();
        expect(focus.hasPrimaryFocus, isTrue, reason: 'at a count of $count');
      }
    });

    testWidgets('$platform, $place: a press goes on', (t) async {
      var pressed = 0;
      await show(t, 0, onPressed: () => pressed++);
      final finger = await t.startGesture(t.getCenter(find.byKey(words)));
      await t.pump(const Duration(milliseconds: 100));
      await show(t, 1, onPressed: () => pressed++);
      await t.pump(const Duration(milliseconds: 100));
      await finger.up();
      await t.pumpAndSettle();
      expect(pressed, 1);
    });

    testWidgets('$platform, $place: a button is as large with it as without', (
      t,
    ) async {
      for (final slot in [null, const Size(200, 60)]) {
        await show(t, 0, slot: slot);
        final without = t.getRect(find.byType(GlassButton));
        await show(t, 3, slot: slot);
        expect(t.getRect(find.byType(GlassButton)), without);
      }
    });

    testWidgets('$platform, $place: at 0 nothing is heard or shown', (t) async {
      await show(t, 3);
      expect(find.text('3'), findsOneWidget);
      expect(t.getSemantics(find.byType(GlassBadge)).value, '3');
      await show(t, 0);
      expect(find.text('0'), findsNothing);
      expect(t.getSemantics(find.byType(GlassBadge)).value, isEmpty);
    });
  }
}
