import 'package:flutter/gestures.dart' show PointerDeviceKind, kPrimaryButton;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A Mac's pop-up for a mouse: a press on its button opens the menu at once; held and moved on to a row, letting go there chooses it; let go
// where it pressed, as a click, the menu stays; moved off and let go beside the rows, it closes.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  Future<void> pump(WidgetTester t) async {
    t.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var sort = 'Name';
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => GlassScope(
          child: Overlay.wrap(
            child: StatefulBuilder(
              builder: (context, set) => Align(
                alignment: const Alignment(0, -.6),
                child: GlassMenu(
                  semanticLabel: 'Sort by',
                  items: [
                    for (final by in const ['Name', 'Date', 'Size'])
                      GlassMenuItem(
                        label: by,
                        checked: sort == by,
                        onSelected: () {
                          chosen.add(by);
                          set(() => sort = by);
                        },
                      ),
                  ],
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Sort by'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<TestGesture> press(WidgetTester t) async {
    final mouse = await t.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryButton,
    );
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(find.text('Sort by')));
    await mouse.down(t.getCenter(find.text('Sort by')));
    await t.pump();
    await t.pump();
    return mouse;
  }

  testWidgets(
    'pressed, moved on to a row and let go there, it chooses that row and closes',
    (t) async {
      await pump(t);
      final mouse = await press(t);
      expect(
        find.text('Date'),
        findsOneWidget,
        reason: 'open while the button is held',
      );
      await mouse.moveTo(t.getCenter(find.text('Date')));
      await t.pump();
      await mouse.up();
      await t.pumpAndSettle();
      expect(chosen, ['Date']);
      expect(find.text('Date'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'clicked, it stays open, and the row chosen next is checked when it opens again',
    (t) async {
      await pump(t);
      final mouse = await press(t);
      await mouse.up();
      await t.pumpAndSettle();
      expect(find.text('Date'), findsOneWidget, reason: 'open after the click');
      await t.tap(find.text('Date'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(chosen, ['Date']);
      await t.tap(find.text('Sort by'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(
        t.getSemantics(find.text('Date')),
        isSemantics(label: 'Date', isChecked: true),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'pressed, moved off and let go beside the rows, it closes and chooses nothing',
    (t) async {
      await pump(t);
      final mouse = await press(t);
      await mouse.moveBy(const Offset(400, 300));
      await t.pump();
      await mouse.up();
      await t.pumpAndSettle();
      expect(chosen, isEmpty);
      expect(find.text('Date'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
