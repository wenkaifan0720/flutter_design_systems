import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/more.dart';

void main() {
  Future<void> open(WidgetTester t, Size size, {VoidCallback? onClose}) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) =>
            MorePage(brightness: Brightness.light, onClose: onClose ?? () {}),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> press(WidgetTester t, Finder what) async {
    await t.tap(what.hitTestable().last);
    for (var i = 0; i < 25; i++) {
      await t.pump(const Duration(milliseconds: 48));
    }
  }

  // A row of the page that is there now.
  Finder row(String words) => find.text(words).hitTestable();
  // A tab, not the title of its page.
  Finder tab(String name) =>
      find.descendant(of: find.byType(GlassTabBar), matching: find.text(name));

  testWidgets('a page opened from More is still open when one comes back', (
    t,
  ) async {
    await open(t, const Size(402, 874));
    expect(row('Bread for the hut'), findsOne);
    await press(t, tab('More'));
    expect(row('Gear'), findsOne);
    await press(t, row('Gear'));
    expect(row('Rope'), findsOne);
    await press(t, tab('Walks'));
    expect(row('Coast walk'), findsOne);
    expect(row('Rope'), findsNothing);
    await press(t, tab('More'));
    expect(row('Rope'), findsOne);
    await press(t, tab('More'));
    expect(row('Rope'), findsNothing);
    expect(row('Gear'), findsOne);
    // Its Back goes to the list, too.
    await press(t, row('Notes'));
    expect(row('Ask at the hut'), findsOne);
    await press(t, find.bySemanticsLabel(RegExp('Back')));
    expect(row('Notes'), findsOne);
    expect(row('Ask at the hut'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('a wide window has the strip in place of More', (t) async {
    await open(t, const Size(1200, 800));
    expect(tab('More'), findsNothing);
    await press(t, tab('Walks'));
    expect(row('Coast walk'), findsOne);
  });
}
