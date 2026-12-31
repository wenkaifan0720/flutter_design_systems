// The painters read here are the parts' own.
// ignore_for_file: avoid_dynamic_calls

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/float.dart' show MenuChevron;
import 'package:liquid_glass_design_ui/src/tones.dart' show AccentTones;

import 'scene.dart';

// A table, a colour well, a row, a path and a rating with a Mac's sizes answer a mouse as a Mac's do.
void main() {
  SceneBinding.instance;
  // A Mac's ink off glass is 85 % of black.
  const ink = Color(0xD8000000), white = Color(0xFFFFFFFF);

  Widget desk(Widget child, {double width = 600, double? height}) => stage(
    GlassSizes.desktop(
      child: SizedBox(width: width, height: height, child: child),
    ),
    color: white,
    size: const Size(1200, 700),
  );

  Future<void> wide(WidgetTester t) async {
    await t.binding.setSurfaceSize(const Size(1200, 700));
    addTearDown(() => t.binding.setSurfaceSize(null));
  }

  Future<TestGesture> press(WidgetTester t, Offset at) async {
    final g = await t.startGesture(at, kind: PointerDeviceKind.mouse);
    addTearDown(g.removePointer);
    await t.pump();
    return g;
  }

  dynamic painter(WidgetTester t, String type, [int i = 0]) => t
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((p) => p.painter)
      .where((p) => '${p.runtimeType}' == type)
      .elementAt(i);
  TextStyle style(WidgetTester t, String words) => t
      .widget<RichText>(
        find.descendant(of: find.text(words), matching: find.byType(RichText)),
      )
      .text
      .style!;

  group('a table', () {
    late int? sorted;
    late bool up;
    setUp(() => (sorted, up) = (null, true));

    Widget table({int chosen = 1, bool? ground}) => StatefulBuilder(
      builder: (context, set) => GlassTable(
        background: ground,
        columns: [
          for (final name in ['Name', 'Folder', 'Due'])
            GlassTableColumn(
              label: Text(name),
              onSort: (i, rises) => set(() => (sorted, up) = (i, rises)),
            ),
        ],
        rows: [
          for (var i = 0; i < 4; i++)
            GlassTableRow(
              cells: [Text('Trail $i'), Text('Folder $i'), Text('Dec $i')],
              selected: chosen == i,
              onSelectChanged: (_) {},
            ),
        ],
        sortColumnIndex: sorted,
        sortAscending: up,
      ),
    );

    testWidgets(
      'a title held down is grey and semibold at once, and at once as '
      'it was',
      (t) async {
        await wide(t);
        await t.pumpWidget(desk(table(), height: 300));
        expect(style(t, 'Folder').fontWeight, FontWeight.w400);
        expect(painter(t, '_DeskTitlePainter', 1).fill, isNull);
        final g = await press(t, t.getCenter(find.text('Folder')));
        expect(style(t, 'Folder').fontWeight, FontWeight.w600);
        expect(painter(t, '_DeskTitlePainter', 1).fill, isNotNull);
        expect(painter(t, '_DeskTitlePainter', 0).fill, isNull);
        expect(style(t, 'Name').fontWeight, FontWeight.w400);
        await g.moveTo(const Offset(5, 690));
        await t.pump();
        expect(painter(t, '_DeskTitlePainter', 1).fill, isNull);
        await g.up();
        await t.pump();
        expect(sorted, isNull);
      },
    );

    testWidgets('the title the rows are sorted by is semibold, its chevron at '
        "the column's end", (t) async {
      await wide(t);
      await t.pumpWidget(desk(table(), height: 300));
      expect(find.byType(MenuChevron), findsNothing);
      await t.tap(find.text('Folder'), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect((sorted, up), (1, true));
      expect(style(t, 'Folder').fontWeight, FontWeight.w600);
      final chevron = t.getRect(find.byType(MenuChevron));
      expect(chevron.width, moreOrLessEquals(7, epsilon: .05));
      // The third column's words are 11 after the line before them, the chevron 7 before it.
      expect(
        t.getTopLeft(find.text('Due')).dx - chevron.right,
        moreOrLessEquals(18, epsilon: .1),
      );
      expect(
        t.widget<MenuChevron>(find.byType(MenuChevron)).way,
        AxisDirection.up,
      );
      await t.tap(find.text('Folder'), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect((sorted, up), (1, false));
    });

    testWidgets('its words stand under their titles, in the ink, the chosen '
        'row all white, with no separators', (t) async {
      await wide(t);
      await t.pumpWidget(desk(table(), height: 300));
      for (final (title, cell) in [
        ('Name', 'Trail 0'),
        ('Folder', 'Folder 0'),
        ('Due', 'Dec 0'),
      ]) {
        expect(
          t.getTopLeft(find.text(title)).dx,
          t.getTopLeft(find.text(cell)).dx,
        );
        expect(style(t, cell).color, ink);
      }
      for (final cell in ['Trail 1', 'Folder 1', 'Dec 1']) {
        expect(style(t, cell).color, white);
      }
      for (var i = 0; i < 4; i++) {
        expect(painter(t, '_TableRowPainter', i).rule, isNull);
      }
    });

    testWidgets('it lies on the page, with no ground of its own unless asked', (
      t,
    ) async {
      await wide(t);
      Finder ground() => find.descendant(
        of: find.byType(GlassTable),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.child != null,
        ),
      );
      await t.pumpWidget(desk(table(), height: 300));
      expect(ground(), findsNothing);
      await t.pumpWidget(desk(table(ground: true), height: 300));
      expect(ground(), findsOneWidget);
      await t.pumpWidget(stage(table(), color: white));
      expect(ground(), findsOneWidget, reason: 'an iPad\'s has one');
    });

    testWidgets('a narrow one keeps its columns', (t) async {
      await wide(t);
      await t.pumpWidget(desk(table(), width: 380, height: 300));
      expect(find.text('Due'), findsOneWidget);
      expect(find.text('Dec 3'), findsOneWidget);
    });
  });

  group('a chosen row lies on a deeper accent', () {
    // What AppKit makes of an app's own accent (NSAccentColorName), read by its public colours on macOS 27.3; blue as a Mac's own accent is.
    for (final (name, accent, light, dark) in [
      ('blue', GlassAccent.blue, 0xFF0064E1, 0xFF0059D1),
      (
        'red',
        const GlassAccent(
          light: Color(0xFFFF383C),
          dark: Color(0xFFFF4245),
          highContrastLight: Color(0xFFE9152D),
          highContrastDark: Color(0xFFFF6165),
        ),
        0xFFE12629,
        0xFFD12729,
      ),
      (
        'green',
        const GlassAccent(
          light: Color(0xFF34C759),
          dark: Color(0xFF30D158),
          highContrastLight: Color(0xFF008932),
          highContrastDark: Color(0xFF4AD968),
        ),
        0xFF22AC45,
        0xFF17A73A,
      ),
    ]) {
      test('as AppKit makes it of $name', () {
        for (final (got, want) in [
          (accent.chosenRow.light, Color(light)),
          (accent.chosenRow.dark, Color(dark)),
        ]) {
          expect(got.r, closeTo(want.r, 2.5 / 255));
          expect(got.g, closeTo(want.g, 2.5 / 255));
          expect(got.b, closeTo(want.b, 2.5 / 255));
        }
      });
    }

    test("white reads on the system's blue", () {
      final row = GlassAccent.blue.chosenRow;
      for (final c in [row.light, row.dark, row.strongLight, row.strongDark]) {
        expect(1.05 / (c.computeLuminance() + .05), greaterThan(4.5));
      }
    });

    for (final desktop in [true, false]) {
      testWidgets(desktop ? "with a Mac's sizes" : "not with an iPad's", (
        t,
      ) async {
        await wide(t);
        final want = desktop
            ? GlassAccent.blue.chosenRow.light
            : GlassAccent.blue.light;
        Widget on(Widget child) => desktop
            ? desk(child, height: 300)
            : stage(
                SizedBox(width: 700, height: 300, child: child),
                color: white,
                size: const Size(1200, 700),
              );
        await t.pumpWidget(
          on(
            const GlassTable(
              columns: [GlassTableColumn(label: Text('Name'))],
              rows: [
                GlassTableRow(cells: [Text('Trail')], selected: true),
              ],
            ),
          ),
        );
        expect(painter(t, '_TableRowPainter').fill, want);
        await t.pumpWidget(
          on(
            GlassColumnList<int>(
              items: const [GlassColumnItem(value: 1, title: Text('Trail'))],
              value: 1,
              onChanged: (_) {},
            ),
          ),
        );
        expect(
          t
              .widgetList(
                find.byWidgetPredicate(
                  (w) => '${w.runtimeType}'.startsWith('_ColumnRow<'),
                ),
              )
              .map((w) => (w as dynamic).fill as Color),
          [want],
        );
      });
    }
  });

  testWidgets("a colour well's rim takes the accent while it is held down and "
      'while its picker is open', (t) async {
    await wide(t);
    await t.pumpWidget(
      GlassApp(
        home: GlassSizes.desktop(
          child: Center(
            child: GlassColorWell(
              value: const Color(0xFF00C3D4),
              onChanged: (_) {},
              semanticLabel: 'Tint',
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final at = t.getCenter(find.byType(GlassColorWell));
    Color rim() => painter(t, '_DeskWellPainter').rim as Color;
    final rest = rim();
    expect(rest.r, rest.b, reason: 'grey');
    expect(rest.a, lessThan(.2));
    final g = await press(t, at);
    final held = rim();
    expect(held.b, greaterThan(held.r + .5), reason: 'the accent');
    await g.up();
    await t.pumpAndSettle();
    expect(find.byType(GlassColorPicker), findsOneWidget);
    expect(rim(), held);
    await t.tapAt(const Offset(5, 690));
    await t.pumpAndSettle();
    expect(find.byType(GlassColorPicker), findsNothing);
    expect(rim(), rest);
  });

  testWidgets('a row held down takes a faint shade of its card', (t) async {
    await wide(t);
    await t.pumpWidget(
      desk(
        GlassListSection(
          children: [
            for (final name in ['Notifications', 'Sounds'])
              GlassListRow(title: Text(name), onTap: () {}),
          ],
        ),
      ),
    );
    final g = await press(t, t.getCenter(find.text('Notifications')));
    final row = painter(t, '_HeldPainter');
    expect(row.held.value, 1);
    expect(row.color.a, lessThan(.05));
    await g.up();
    await t.pumpAndSettle();
    expect(painter(t, '_HeldPainter').held.value, closeTo(0, .01));
  });

  testWidgets('a place of a path held down is in the ink with the chevron '
      'after it, the others grey', (t) async {
    await wide(t);
    int? to;
    await t.pumpWidget(
      desk(
        GlassBreadcrumb(
          items: const ['Trails', 'Meadow', 'Signs'],
          onSelected: (i) => to = i,
        ),
      ),
    );
    List<Color> chevrons() => [
      for (final c in t.widgetList<MenuChevron>(find.byType(MenuChevron)))
        c.color,
    ];
    final grey = style(t, 'Trails').color!;
    expect(grey.a, lessThan(.6));
    expect(style(t, 'Signs').color, grey);
    expect(style(t, 'Signs').fontWeight, FontWeight.w400);
    expect(chevrons(), [grey, grey]);
    final g = await press(t, t.getCenter(find.text('Meadow')));
    expect(style(t, 'Meadow').color, ink);
    expect(style(t, 'Trails').color, grey);
    expect(chevrons(), [grey, ink]);
    await t.pump(const Duration(milliseconds: 150));
    await g.up();
    await t.pump();
    expect(to, 1);
    expect(style(t, 'Meadow').color, grey);
    expect(chevrons(), [grey, grey]);
    // The chevron belongs to the place before it.
    await t.tapAt(
      t.getCenter(find.byType(MenuChevron).first),
      kind: PointerDeviceKind.mouse,
    );
    expect(to, 0);
  });

  testWidgets('a rating shows its value under a mouse, and the press sets it '
      'with no star larger', (t) async {
    await wide(t);
    var value = 3.0;
    await t.pumpWidget(
      desk(
        Center(
          child: StatefulBuilder(
            builder: (context, set) => GlassRating(
              value: value,
              onChanged: (v) => set(() => value = v),
            ),
          ),
        ),
      ),
    );
    List<(double, double)> stars() => [
      for (var i = 0; i < 5; i++)
        (
          painter(t, '_Star', i).fill as double,
          painter(t, '_Star', i).more as double,
        ),
    ];
    Offset star(int i) => t.getCenter(
      find
          .byWidgetPredicate(
            (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Star',
          )
          .at(i),
    );
    final rest = stars();
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: star(4));
    await t.pump();
    expect(stars(), rest);
    await mouse.moveTo(star(0));
    await t.pump();
    expect(stars(), rest);
    await mouse.moveTo(star(1));
    await mouse.down(star(1));
    await t.pump();
    expect(stars(), [
      (1.0, 1.0),
      (1.0, 1.0),
      (0.0, 0.0),
      (0.0, 0.0),
      (0.0, 0.0),
    ]);
    await t.pump(const Duration(milliseconds: 200));
    for (final s in t.widgetList<AnimatedScale>(find.byType(AnimatedScale))) {
      expect(s.scale, 1);
    }
    await mouse.up();
    await t.pump();
    expect(value, 2);
    await mouse.moveTo(star(4));
    await t.pump();
    expect(stars(), [
      (1.0, 1.0),
      (1.0, 1.0),
      (0.0, 0.0),
      (0.0, 0.0),
      (0.0, 0.0),
    ]);
  });
}
