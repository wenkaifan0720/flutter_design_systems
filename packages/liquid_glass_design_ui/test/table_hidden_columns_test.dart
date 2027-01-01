import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// People hide and show a table's columns: with a Mac's sizes by a right click on the titles, with an iPad's by the ··· after them.
void main() {
  const columns = [
    GlassTableColumn(id: 'name', label: Text('Name'), hideable: false),
    GlassTableColumn(id: 'date', label: Text('Changed')),
    GlassTableColumn(id: 'size', label: Text('Size')),
    GlassTableColumn(id: 'tags', label: Text('Tags'), startsHidden: true),
  ];
  late GlassTableLayout layout;
  late List<GlassTableLayout> told;

  setUp(() {
    layout = const GlassTableLayout();
    told = [];
  });

  Future<void> show(
    WidgetTester t, {
    required bool mac,
    double width = 834,
    List<GlassTableColumn> columns = columns,
    bool opens = false,
    bool changes = true,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..physicalSize = Size(width, 600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final table = StatefulBuilder(
      builder: (context, set) => GlassTable(
        columns: columns,
        rows: [
          for (var i = 0; i < 4; i++)
            GlassTableRow(
              key: ValueKey(i),
              cells: [for (final column in columns) Text('${column.id} $i')],
              onExpansionChanged: opens ? (_) {} : null,
            ),
        ],
        layout: layout,
        onLayoutChanged: changes
            ? (now) {
                told.add(now);
                set(() => layout = now);
              }
            : null,
      ),
    );
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: mac
              ? GlassSizes.desktop(child: table)
              : GlassSizes.touch(child: table),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Whether the words are a menu's: they are drawn over the table, not in it.
  bool ofMenu(Element e) {
    final table = find.byType(GlassTable).evaluate().single.renderObject;
    for (var up = e.renderObject; up != null; up = up.parent) {
      if (up == table) return false;
    }
    return true;
  }

  Finder text(String words, {required bool menu}) => find.byElementPredicate(
    (e) =>
        e.widget is Text &&
        (e.widget as Text).data == words &&
        ofMenu(e) == menu,
    description: '"$words"${menu ? ' in the menu' : ''}',
  );
  Finder title(String words) => text(words, menu: false);
  Finder row(String words) => text(words, menu: true);

  // The rows of the menu that is open, from the top down.
  List<String> menu(WidgetTester t) {
    final all = <(double, String)>[
      for (final e in find.byType(Text).evaluate())
        if (ofMenu(e))
          (
            (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
            (e.widget as Text).data!,
          ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, words) in all) words];
  }

  Future<void> rightClick(WidgetTester t, Offset at) async {
    await t.tapAt(at, buttons: kSecondaryButton, kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
  }

  testWidgets("with a Mac's sizes a right click on a title hides its column", (
    t,
  ) async {
    await show(t, mac: true);
    final before = t.getTopLeft(title('Size')).dx;
    await rightClick(t, t.getCenter(title('Changed')));
    expect(menu(t), [
      'Hide “Changed”',
      'Name',
      'Changed',
      'Size',
      'Tags',
      'Show All',
    ]);
    await t.tap(row('Hide “Changed”'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(menu(t), isEmpty);
    expect(told.single.shown, {'date': false});
    expect(title('Changed'), findsNothing);
    expect(find.text('date 0'), findsNothing);
    expect(t.getTopLeft(title('Size')).dx, lessThan(before));
    // Where they aren't a title too, after the last one, it has no row to hide one.
    await rightClick(t, Offset(829, t.getCenter(title('Size')).dy));
    expect(menu(t), ['Name', 'Changed', 'Size', 'Tags', 'Show All']);
    await t.tap(row('Changed'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(t.getTopLeft(title('Size')).dx, closeTo(before, .01));
    // One that can't go has no row for it, and the others do nothing to it.
    await rightClick(t, t.getCenter(title('Name')));
    expect(menu(t).first, 'Name');
    await t.tap(row('Name'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(title('Name'), findsOneWidget);
    await t.tap(row('Show All'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(title('Tags'), findsOneWidget);
    expect(layout.shown, {'date': true, 'tags': true});
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final way in TextDirection.values) {
    testWidgets(
      "with an iPad's sizes the ··· after the titles does, ${way.name}",
      (t) async {
        await show(t, mac: false, way: way);
        final dots = find.byWidgetPredicate(
          (w) => w is GlassMenu && w.semanticLabel == 'Columns',
        );
        final ltr = way == TextDirection.ltr,
            table = t.getRect(find.byType(GlassTable)),
            at = t.getRect(dots);
        expect(at.width, 44);
        expect(at.height, closeTo(42, .2));
        // The dots, 19 wide, end where the lines under the rows do, 20 from the edge.
        expect(
          ltr ? at.center.dx + 9.5 : at.center.dx - 9.5,
          closeTo(ltr ? table.right - 20 : table.left + 20, 1),
        );
        await t.tap(dots);
        await t.pumpAndSettle();
        expect(menu(t), ['Changed', 'Size', 'Tags', 'Show All']);
        await t.tap(row('Size'));
        await t.pumpAndSettle();
        expect(menu(t), isEmpty);
        expect(title('Size'), findsNothing);
        await t.tap(dots);
        await t.pumpAndSettle();
        await t.tap(row('Show All'));
        await t.pumpAndSettle();
        expect(title('Tags'), findsOneWidget);
        expect(title('Size'), findsOneWidget);
        // A finger that holds a title moves it and opens nothing; the second button of a mouse opens the same menu.
        final finger = await t.startGesture(t.getCenter(title('Size')));
        await t.pump(const Duration(seconds: 1));
        expect(menu(t), isEmpty);
        await finger.up();
        await t.pumpAndSettle();
        await rightClick(t, t.getCenter(title('Size')));
        expect(menu(t), ['Changed', 'Size', 'Tags', 'Show All']);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('the ··· stays as the titles scroll sideways under it', (
    t,
  ) async {
    layout = const GlassTableLayout(
      widths: {'name': 500, 'date': 400, 'size': 300},
      room: 700,
    );
    await show(t, mac: false);
    final dots = find.byWidgetPredicate(
      (w) => w is GlassMenu && w.semanticLabel == 'Columns',
    );
    final at = t.getRect(dots);
    await t.drag(find.text('name 1'), const Offset(-2000, 0));
    await t.pumpAndSettle();
    expect(t.getRect(dots), at);
    // All the way along the last column ends before it, as the titles do.
    expect(
      t
          .getRect(
            find
                .ancestor(
                  of: title('Size'),
                  matching: find.byType(MergeSemantics),
                )
                .first,
          )
          .right,
      closeTo(834 - 20 - 34, .01),
    );
  });

  testWidgets('there is no menu where no column can go', (t) async {
    const held = [
      GlassTableColumn(id: 'name', label: Text('Name'), hideable: false),
      GlassTableColumn(id: 'size', label: Text('Size'), hideable: false),
    ];
    await show(t, mac: false, columns: held);
    expect(find.byType(GlassMenu), findsNothing);
    await show(t, mac: false, changes: false);
    expect(find.byType(GlassMenu), findsNothing);
    await show(t, mac: true, columns: held);
    await rightClick(t, t.getCenter(title('Size')));
    expect(menu(t), isEmpty);
  });

  testWidgets(
    'where the table can not be used the ··· stays, and opens nothing',
    (t) async {
      Future<Rect> size({required bool enabled}) async {
        t.view
          ..physicalSize = const Size(834, 600)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          GlassApp(
            home: GlassSizes.touch(
              child: GlassTable(
                columns: columns,
                rows: const [],
                onLayoutChanged: told.add,
                enabled: enabled,
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        return t.getRect(title('Size'));
      }

      final at = await size(enabled: true);
      expect(await size(enabled: false), at);
      expect(find.byType(GlassMenu), findsNothing);
      await t.tapAt(const Offset(805, 21));
      await rightClick(t, at.center);
      expect(menu(t), isEmpty);
    },
  );

  testWidgets('keys open it on a title, and the next title has them after', (
    t,
  ) async {
    await show(t, mac: true);
    String? on() {
      final focus = FocusManager.instance.primaryFocus?.context;
      for (final words in ['Name', 'Changed', 'Size', 'Tags']) {
        final found = title(words);
        if (found.evaluate().isEmpty || focus == null) continue;
        if (find
            .descendant(
              of: find.byElementPredicate((e) => e == focus),
              matching: found,
            )
            .evaluate()
            .isNotEmpty) {
          return words;
        }
      }
      return null;
    }

    while (on() != 'Changed') {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
    }
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.f10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pumpAndSettle();
    expect(menu(t).first, 'Hide “Changed”');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(on(), 'Changed');
    await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(title('Changed'), findsNothing);
    expect(on(), 'Size');
  });

  testWidgets('a screen reader opens it from a title, and hears the ticks', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await show(t, mac: false);
    final heading = t.getSemantics(title('Size'));
    heading.owner!.performAction(
      heading.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Choose columns'),
      ),
    );
    await t.pumpAndSettle();
    expect(menu(t), ['Changed', 'Size', 'Tags', 'Show All']);
    expect(
      t.getSemantics(row('Changed')),
      isSemantics(label: 'Changed', isChecked: true, hasCheckedState: true),
    );
    expect(
      t.getSemantics(row('Tags')),
      isSemantics(label: 'Tags', isChecked: false, hasCheckedState: true),
    );
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('where only one column shows it is the first not hidden', (
    t,
  ) async {
    await show(t, mac: false, width: 402);
    expect(find.text('name 0'), findsOneWidget);
    expect(find.byType(GlassMenu), findsNothing);
    layout = const GlassTableLayout(shown: {'name': false});
    await show(t, mac: false, width: 402);
    expect(find.text('name 0'), findsNothing);
    expect(find.text('date 0'), findsOneWidget);
  });

  testWidgets('where rows open the first column stays, whatever was saved', (
    t,
  ) async {
    layout = const GlassTableLayout(shown: {'name': false, 'size': false});
    await show(
      t,
      mac: true,
      opens: true,
      columns: const [
        GlassTableColumn(id: 'name', label: Text('Name')),
        GlassTableColumn(id: 'date', label: Text('Changed')),
        GlassTableColumn(id: 'size', label: Text('Size')),
      ],
    );
    expect(title('Name'), findsOneWidget);
    expect(title('Size'), findsNothing);
    await rightClick(t, t.getCenter(title('Name')));
    expect(menu(t).first, 'Name');
  });

  testWidgets('a layout that 1.6.0 saved shows as it did', (t) async {
    layout = GlassTableLayout.fromJson(
      jsonDecode(
        '{"order":["size","name","date"],'
        '"widths":{"name":300.0,"date":250.0,"size":264.0},"room":814.0}',
      ) as Map<String, Object?>,
    );
    await show(t, mac: true);
    expect(
      t.getTopLeft(title('Size')).dx,
      lessThan(t.getTopLeft(title('Name')).dx),
    );
    expect(
      t.getTopLeft(title('Changed')).dx - t.getTopLeft(title('Name')).dx,
      closeTo(300, .01),
    );
    expect(title('Tags'), findsNothing);
    expect(told, isEmpty);
  });
}
