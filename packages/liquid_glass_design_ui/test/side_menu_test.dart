import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// On a screen as wide as an iPad's a submenu lies beside its menu, and one of its own beside that.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);
  GlassMenuItem item(String name) =>
      GlassMenuItem(label: name, onSelected: () => chosen.add(name));
  late List<GlassMenuItem> items;
  setUp(
    () => items = [
      item('Copy'),
      GlassMenuItem.submenu(
        label: 'Sort By',
        items: [
          item('Date'),
          GlassMenuItem.submenu(
            label: 'Name',
            items: [item('First'), item('Last')],
          ),
          item('Size'),
        ],
      ),
      item('Delete'),
    ],
  );

  Future<void> show(
    WidgetTester t, {
    AlignmentDirectional at = AlignmentDirectional.topStart,
    TextDirection way = TextDirection.ltr,
    Size size = const Size(820, 1180),
    bool keys = false,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: Padding(
            padding: const EdgeInsets.all(60),
            child: Align(
              alignment: at,
              child: GlassMenu(
                items: items,
                semanticLabel: 'More',
                child: const SizedBox.square(
                  key: Key('button'),
                  dimension: 48,
                  child: ColoredBox(color: Color(0xFF606060)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (keys) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
    } else {
      await t.tap(find.byKey(const Key('button')));
    }
    await t.pumpAndSettle();
  }

  Rect row(WidgetTester t, String name) => t.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(GlassRow)).first,
  );
  Rect glass(WidgetTester t, String name) => t.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(GlassRows)).first,
  );
  Future<void> tap(WidgetTester t, String name) async {
    await t.tap(find.text(name));
    await t.pumpAndSettle();
  }

  for (final way in TextDirection.values) {
    final ltr = way == TextDirection.ltr;
    group('${way.name}:', () {
      testWidgets('it is after the menu, level with its row', (t) async {
        await show(t, way: way);
        await tap(t, 'Sort By');
        final menu = glass(t, 'Copy'), sub = glass(t, 'Date');
        expect(
          ltr ? sub.left : menu.left,
          greaterThan(ltr ? menu.right - 16 : sub.right - 16),
        );
        expect(
          row(t, 'Date').center.dy,
          moreOrLessEquals(row(t, 'Sort By').center.dy, epsilon: 1),
        );
        // The row is named once: the submenu has no heading.
        expect(find.text('Sort By'), findsOneWidget);
      });

      testWidgets('with no room there it is before the menu', (t) async {
        await show(t, way: way, at: AlignmentDirectional.topEnd);
        await tap(t, 'Sort By');
        final menu = glass(t, 'Copy'), sub = glass(t, 'Date');
        expect(
          ltr ? menu.left : sub.left,
          greaterThan(ltr ? sub.right - 16 : menu.right - 16),
        );
      });

      testWidgets('its own submenu is beside it, all of it on the screen', (
        t,
      ) async {
        await show(t, way: way);
        await tap(t, 'Sort By');
        await tap(t, 'Name');
        final sub = glass(t, 'Date'), third = glass(t, 'First');
        expect(
          ltr ? third.left : sub.left,
          greaterThan(ltr ? sub.right - 16 : third.right - 16),
        );
        expect(third.left, greaterThanOrEqualTo(8));
        expect(third.right, lessThanOrEqualTo(812));
        await tap(t, 'Last');
        expect(chosen, ['Last']);
        expect(find.text('Copy'), findsNothing);
      });

      testWidgets('the arrow after opens it and the one before goes back', (
        t,
      ) async {
        final on = ltr
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft,
            back = ltr
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight;
        Future<void> press(LogicalKeyboardKey key) async {
          await t.sendKeyEvent(key);
          await t.pumpAndSettle();
        }

        await show(t, way: way, keys: true);
        await press(LogicalKeyboardKey.arrowDown);
        await press(on);
        expect(find.text('Date'), findsOneWidget);
        await press(LogicalKeyboardKey.arrowDown);
        await press(on);
        expect(find.text('First'), findsOneWidget);
        await press(back);
        expect(find.text('First'), findsNothing);
        expect(find.text('Date'), findsOneWidget);
        await press(LogicalKeyboardKey.escape);
        expect(find.text('Date'), findsNothing);
        expect(find.text('Copy'), findsOneWidget);
        // The keyboard is back on the row it came from.
        await press(LogicalKeyboardKey.arrowDown);
        await press(LogicalKeyboardKey.enter);
        expect(chosen, ['Delete']);
      });
    });
  }

  for (final (at, name) in [
    (AlignmentDirectional.topStart, 'after'),
    (AlignmentDirectional.topEnd, 'before'),
  ]) {
    testWidgets('it grows out of its row, $name the menu', (t) async {
      await show(t, at: at);
      final from = row(t, 'Sort By');
      await t.tap(find.text('Sort By'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      final small = glass(t, 'Date');
      expect(small.top, lessThan(from.center.dy));
      expect(small.bottom, greaterThan(from.center.dy));
      await t.pumpAndSettle();
      final all = glass(t, 'Date');
      expect(small.width, lessThan(all.width * .95));
      expect(small.width / all.width, closeTo(small.height / all.height, .01));
      // The glass is 8 larger than its rows on each side.
      final pad = 8 * .99, grown = small.width / all.width;
      final edge = name == 'after'
          ? (small.left - pad * grown, all.left - pad)
          : (small.right + pad * grown, all.right + pad);
      expect(edge.$1, closeTo(edge.$2, .1));
    });
  }

  testWidgets('a tap on the menu puts it away and chooses nothing', (t) async {
    await show(t);
    await tap(t, 'Sort By');
    await tap(t, 'Name');
    await t.tapAt(row(t, 'Date').center);
    await t.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(find.text('Date'), findsOneWidget);
    await t.tapAt(row(t, 'Copy').centerLeft + const Offset(40, 0));
    await t.pumpAndSettle();
    expect(find.text('Date'), findsNothing);
    expect(find.text('Copy'), findsOneWidget);
    expect(chosen, isEmpty);
  });

  testWidgets('a tap beside them closes them all', (t) async {
    await show(t);
    await tap(t, 'Sort By');
    await t.tapAt(const Offset(600, 1000));
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);
    expect(find.text('Date'), findsNothing);
  });

  testWidgets('out of a menu that opened upwards it is on the screen', (
    t,
  ) async {
    await show(t, at: AlignmentDirectional.bottomStart);
    await tap(t, 'Sort By');
    expect(
      glass(t, 'Date').bottom,
      lessThanOrEqualTo(glass(t, 'Copy').bottom + 3),
    );
    expect(row(t, 'Size').top, lessThan(row(t, 'Date').top));
  });

  testWidgets('it can have a row that is on when the menu has one', (t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(820, 1180);
    addTearDown(t.view.reset);
    GlassMenuItem on(String name) =>
        GlassMenuItem(label: name, checked: true, onSelected: () {});
    await t.pumpWidget(
      GlassApp(
        home: Center(
          child: GlassMenu(
            items: [
              on('Show Done'),
              GlassMenuItem.submenu(
                label: 'Sort By',
                items: [on('Date'), item('Name')],
              ),
            ],
            child: const SizedBox.square(key: Key('button'), dimension: 48),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('button')));
    await t.pumpAndSettle();
    await tap(t, 'Sort By');
    expect(t.takeException(), isNull);
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Show Done'), findsOneWidget);
  });

  testWidgets('groups are 17 apart, the line 20 from the sides', (t) async {
    items.insert(2, const GlassMenuItem.divider());
    await show(t);
    expect(row(t, 'Delete').top - row(t, 'Sort By').bottom, 17);
    final line = t.getRect(
      find.byWidgetPredicate(
        (w) => w is SizedBox && w.height == 1 && w.width == double.infinity,
      ),
    );
    expect(line.top - row(t, 'Sort By').bottom, 8);
    expect(line.left - glass(t, 'Copy').left, 12);
    expect(glass(t, 'Copy').right - line.right, 12);
  });

  testWidgets('on a phone it lies over the menu', (t) async {
    await show(t, size: const Size(390, 844));
    await tap(t, 'Sort By');
    expect(find.text('Sort By'), findsNWidgets(2));
    expect(
      glass(t, 'Date').center.dx,
      moreOrLessEquals(glass(t, 'Copy').center.dx, epsilon: 1),
    );
  });
}
