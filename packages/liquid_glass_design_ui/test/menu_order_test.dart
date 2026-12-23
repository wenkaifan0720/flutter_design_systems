import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A touch menu's first row is the one nearest its button, as Apple's: opened upwards, the rows go up from the button.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);
  GlassMenuItem item(String name, {bool destructive = false}) => GlassMenuItem(
    label: name,
    destructive: destructive,
    onSelected: () => chosen.add(name),
  );
  List<GlassMenuItem> items() => [
    item('Copy'),
    GlassMenuItem.submenu(
      label: 'Sort By',
      items: [item('Date'), item('Name'), item('Size')],
    ),
    const GlassMenuItem.divider(),
    item('Delete', destructive: true),
  ];
  const button = SizedBox.square(
    key: Key('button'),
    dimension: 48,
    child: ColoredBox(color: Color(0xFF606060)),
  );

  Future<void> show(
    WidgetTester t,
    Widget child, {
    required bool foot,
    Size size = const Size(390, 844),
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Padding(
          padding: const EdgeInsets.all(60),
          child: Align(
            alignment: foot
                ? AlignmentDirectional.bottomEnd
                : AlignmentDirectional.topEnd,
            child: child,
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester t) async {
    await t.tap(find.byKey(const Key('button')));
    await t.pumpAndSettle();
  }

  // The names from the top down.
  List<String> seen(WidgetTester t, List<String> names) =>
      [...names]..sort((a, b) {
        double top(String name) => t.getRect(find.text(name).last).top;
        return top(a).compareTo(top(b));
      });
  const all = ['Copy', 'Sort By', 'Delete'];

  for (final (name, size, gap) in [
    ('a phone', const Size(390, 844), 21.0),
    ('an iPad', const Size(820, 1180), 17.0),
  ]) {
    testWidgets('on $name the rows go down from a button at the top', (
      t,
    ) async {
      await show(
        t,
        GlassMenu(items: items(), child: button),
        foot: false,
        size: size,
      );
      await open(t);
      expect(seen(t, all), all);
    });

    testWidgets('on $name they go up from a button at the foot', (t) async {
      await show(
        t,
        GlassMenu(items: items(), child: button),
        foot: true,
        size: size,
      );
      await open(t);
      expect(seen(t, all), all.reversed);
      // The line stays between its groups.
      final row = find.byType(GlassRow);
      Rect of(String name) =>
          t.getRect(find.ancestor(of: find.text(name), matching: row).first);
      expect(
        of('Sort By').top - of('Delete').bottom,
        moreOrLessEquals(gap, epsilon: .1),
      );
      expect(of('Copy').top, moreOrLessEquals(of('Sort By').bottom));

      // Its rows answer where they show.
      await t.tapAt(of('Delete').center);
      await t.pumpAndSettle();
      expect(chosen, ['Delete']);
    });
  }

  testWidgets('a submenu of it goes up too, under its heading', (t) async {
    await show(t, GlassMenu(items: items(), child: button), foot: true);
    await open(t);
    await t.tap(find.text('Sort By'));
    await t.pumpAndSettle();
    expect(seen(t, ['Date', 'Name', 'Size', 'Sort By']), [
      'Sort By',
      'Size',
      'Name',
      'Date',
    ]);
  });

  testWidgets('with a fixed order they stay as written', (t) async {
    await show(
      t,
      GlassMenu(items: items(), fixedOrder: true, child: button),
      foot: true,
    );
    await open(t);
    expect(seen(t, all), all);
    await t.tap(find.text('Sort By'));
    await t.pumpAndSettle();
    expect(seen(t, ['Date', 'Name', 'Size']), ['Date', 'Name', 'Size']);
  });

  testWidgets('a context menu keeps them as written', (t) async {
    await show(t, GlassContextMenu(items: items(), child: button), foot: true);
    final finger = await t.startGesture(
      t.getCenter(find.byKey(const Key('button'))),
    );
    await t.pump(const Duration(milliseconds: 800));
    await finger.up();
    await t.pumpAndSettle();
    expect(seen(t, all), all);
  });

  testWidgets('the arrows and a screen reader take them as they show', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await show(t, GlassMenu(items: items(), child: button), foot: true);
    await open(t);
    final heard = [
      for (final node in t.semantics.simulatedAccessibilityTraversal())
        if (all.contains(node.label)) node.label,
    ];
    expect(heard, all.reversed);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(chosen, ['Delete']);
    semantics.dispose();
  });
}
