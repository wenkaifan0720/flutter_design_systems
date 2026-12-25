import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An iPad's context menu: its measures and its submenus, on a screen of 834 by 1210.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);
  GlassMenuItem item(String name) =>
      GlassMenuItem(label: name, onSelected: () => chosen.add(name));
  const icon = SizedBox.square(dimension: 18);
  List<GlassMenuItem> grouped({bool deep = false}) => [
    GlassMenuItem(
      label: 'Copy',
      icon: icon,
      onSelected: () => chosen.add('Copy'),
    ),
    GlassMenuItem.submenu(
      label: 'Sort By',
      icon: icon,
      items: [
        item('Date'),
        item('Name'),
        item('Size'),
        if (deep)
          GlassMenuItem.submenu(
            label: 'Order',
            items: [item('Up'), item('Down')],
          ),
      ],
    ),
    GlassMenuItem.submenu(
      label: 'Label',
      subtitle: 'None',
      items: [item('Work'), item('Home')],
    ),
    const GlassMenuItem.divider(),
    GlassMenuItem(
      label: 'Delete',
      icon: icon,
      destructive: true,
      onSelected: () => chosen.add('Delete'),
    ),
  ];

  // Holds a view 116.7 by 101.4 with 30 points round it, at [at] of the screen's safe area.
  Future<void> show(
    WidgetTester t,
    List<GlassMenuItem> items, {
    AlignmentDirectional at = AlignmentDirectional.center,
    TextDirection way = TextDirection.ltr,
    Size size = const Size(834, 1210),
    double text = 1,
    bool settle = true,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = const FakeViewPadding(top: 32, bottom: 20);
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Align(
                alignment: at,
                child: GlassContextMenu(
                  items: items,
                  child: const ColoredBox(
                    key: Key('view'),
                    color: Color(0xFFFFCC00),
                    child: SizedBox(width: 116.7, height: 101.4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final finger = await t.startGesture(
      t.getCenter(find.byKey(const Key('view'))),
    );
    await t.pump(const Duration(milliseconds: 800));
    await finger.up();
    if (settle) await t.pumpAndSettle();
  }

  Rect row(WidgetTester t, String name) => t.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(GlassRow)).first,
  );
  Rect glass(WidgetTester t, String name) => t.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(Glass)).first,
  );
  Future<void> tap(WidgetTester t, String name) async {
    await t.tap(find.text(name));
    await t.pumpAndSettle();
  }

  // Apple's rows are as wide as the glass, ours 8 further in on each side.
  void at(WidgetTester t, String name, Rect apple) {
    final ours = row(t, name);
    for (final (got, want) in [
      (ours.left - 8, apple.left),
      (ours.top, apple.top),
      (ours.right + 8, apple.right),
      (ours.bottom, apple.bottom),
    ]) {
      expect(got, closeTo(want, 1), reason: '$name: $ours, not $apple');
    }
  }

  testWidgets("its rows are an iPad's", (t) async {
    await show(t, grouped());
    at(t, 'Copy', const Rect.fromLTWH(299.5, 697, 236, 38));
    at(t, 'Sort By', const Rect.fromLTWH(299.5, 735, 236, 38));
    at(t, 'Label', const Rect.fromLTWH(299.5, 773, 236, 54));
    at(t, 'Delete', const Rect.fromLTWH(299.5, 844, 236, 38));
  });

  testWidgets('without a submenu it is a little narrower', (t) async {
    await show(t, [item('Argentina'), item('Australia')]);
    expect(glass(t, 'Argentina').width, closeTo(224, .01));
  });

  testWidgets('at accessibility text it is wider, its words alone', (t) async {
    await show(t, grouped(), text: 28 / 17);
    expect(glass(t, 'Copy').width, closeTo(343, .01));
    expect(row(t, 'Copy').height, closeTo(61, .1));
    expect(find.byWidget(icon), findsNothing);
  });

  testWidgets('a submenu opens beside it, level with its row', (t) async {
    await show(t, grouped());
    await tap(t, 'Sort By');
    at(t, 'Date', const Rect.fromLTWH(524.4, 734.6, 221.8, 37.6));
    at(t, 'Size', const Rect.fromLTWH(524.4, 809.9, 221.8, 37.6));
    // The menu draws back a little.
    expect(glass(t, 'Copy').width, closeTo(236 * .99, .1));
    await tap(t, 'Name');
    expect(chosen, ['Name']);
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('of a menu that stands over what is held, too', (t) async {
    await show(t, grouped(), at: AlignmentDirectional.bottomCenter);
    at(t, 'Copy', const Rect.fromLTWH(299.5, 839, 236, 38));
    await tap(t, 'Sort By');
    at(t, 'Date', const Rect.fromLTWH(524.4, 878.7, 221.8, 37.6));
  });

  testWidgets('with no room after it, before it', (t) async {
    await show(t, grouped(), at: AlignmentDirectional.topEnd);
    at(t, 'Copy', const Rect.fromLTWH(577, 198.5, 236, 38));
    await tap(t, 'Sort By');
    at(t, 'Date', const Rect.fromLTWH(367.3, 236.1, 221.8, 37.6));
  });

  testWidgets('a third lies where there is room', (t) async {
    await show(t, grouped(deep: true));
    await tap(t, 'Sort By');
    await tap(t, 'Order');
    at(t, 'Up', const Rect.fromLTWH(312.6, 847.6, 221.8, 37.6));
    await tap(t, 'Down');
    expect(chosen, ['Down']);
  });

  testWidgets('right to left it is all the other way round', (t) async {
    await show(t, grouped(), way: TextDirection.rtl);
    await tap(t, 'Sort By');
    expect(glass(t, 'Date').right, closeTo(834 - 524.4, 1));
  });

  for (final way in TextDirection.values) {
    testWidgets('the arrows go in and out, ${way.name}', (t) async {
      final ltr = way == TextDirection.ltr,
          on = ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
          back = ltr
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight;
      Future<void> press(LogicalKeyboardKey key) async {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
      }

      await show(t, grouped(deep: true), way: way);
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.arrowDown);
      await press(on);
      expect(find.text('Date'), findsOneWidget);
      await press(LogicalKeyboardKey.arrowUp);
      await press(on);
      expect(find.text('Up'), findsOneWidget);
      await press(back);
      expect(find.text('Up'), findsNothing);
      await press(LogicalKeyboardKey.escape);
      expect(find.text('Date'), findsNothing);
      expect(find.text('Copy'), findsOneWidget);
      // The keyboard is back on the row it came from.
      await press(LogicalKeyboardKey.arrowUp);
      await press(LogicalKeyboardKey.enter);
      expect(chosen, ['Copy']);
    });
  }

  testWidgets('a tap on the menu puts its submenu away', (t) async {
    await show(t, grouped());
    await tap(t, 'Sort By');
    await t.tap(find.text('Copy'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.text('Date'), findsNothing);
    expect(chosen, isEmpty);
    await tap(t, 'Copy');
    expect(chosen, ['Copy']);
  });

  // On an iPad that lies on its side: how many rows, where the view is, and where the glass is then.
  for (final (rows, place, where, glassAt) in [
    (6, AlignmentDirectional.center, 'under it', const Offset(493.5, 501)),
    (13, AlignmentDirectional.center, 'after it', const Offset(692, 284)),
    (24, AlignmentDirectional.center, 'after it', const Offset(692, 274)),
    (24, AlignmentDirectional.topEnd, 'before it', const Offset(811.5, 54.5)),
    (13, AlignmentDirectional.bottomEnd, 'over it', const Offset(965, 146)),
  ]) {
    testWidgets('$rows rows, the view at $place, stand $where', (t) async {
      await show(
        t,
        [for (var i = 1; i <= rows; i++) item('Row $i')],
        at: place,
        size: const Size(1210, 834),
      );
      final at = glass(t, 'Row 1');
      expect(at.left, closeTo(glassAt.dx, 1));
      expect(at.top, closeTo(glassAt.dy, 1));
      expect(at.width, closeTo(224, .01));
      expect(at.height, closeTo(math.min(rows * 38 + 16, 520), .01));
    });
  }

  // Upright there is room for all 24 rows under a view at the top.
  testWidgets('all rows under it, where they would fit', (t) async {
    await show(t, [
      for (var i = 1; i <= 24; i++) item('Row $i'),
    ], at: AlignmentDirectional.topCenter);
    final at = glass(t, 'Row 1');
    expect(at.left, closeTo(305.5, 1));
    expect(at.top, closeTo(190.5, 1));
    expect(at.height, closeTo(520, .01));
  });

  testWidgets('right to left a long one stands before it', (t) async {
    await show(
      t,
      [for (var i = 1; i <= 24; i++) item('Row $i')],
      size: const Size(1210, 834),
      way: TextDirection.rtl,
    );
    expect(glass(t, 'Row 1').right, closeTo(1210 - 692, 1));
  });

  for (final way in TextDirection.values) {
    testWidgets(
      'on a phone it comes from behind the middle of the view, ${way.name}',
      (t) async {
        final ltr = way == TextDirection.ltr;
        await show(
          t,
          [item('Copy'), item('Share')],
          at: ltr ? AlignmentDirectional.topStart : AlignmentDirectional.topEnd,
          way: way,
          size: const Size(390, 844),
          settle: false,
        );
        final held = t.getRect(find.byType(GlassContextMenu)).center;
        await t.pump(const Duration(milliseconds: 16));
        await t.pump(const Duration(milliseconds: 50));
        final small = glass(t, 'Copy');
        await t.pumpAndSettle();
        final whole = glass(t, 'Copy');
        // As far on its way as it is large: .2 of its size at the start, all of it at the end.
        final far = (small.width / whole.width - .2) / .8;
        expect(far, inExclusiveRange(.2, .97));
        final top = Offset.lerp(held, whole.topCenter, far)!;
        expect(small.center.dx, closeTo(top.dx, 1));
        expect(small.top, closeTo(top.dy, 1));
      },
    );
  }

  for (final (size, screen) in [
    (const Size(834, 1210), 'an iPad'),
    (const Size(390, 844), 'a phone'),
  ]) {
    testWidgets('closing takes the submenus along on $screen', (t) async {
      await show(t, grouped(), size: size);
      await tap(t, 'Sort By');
      double shown() {
        final fade = find.ancestor(
          of: find.text('Date'),
          matching: find.byType(FadeTransition),
        );
        return fade.evaluate().isEmpty
            ? 0
            : t.widget<FadeTransition>(fade.first).opacity.value;
      }

      expect(shown(), 1);
      await t.tapAt(const Offset(20, 40));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(shown(), lessThan(.5));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(chosen, isEmpty);
    });
  }
}
