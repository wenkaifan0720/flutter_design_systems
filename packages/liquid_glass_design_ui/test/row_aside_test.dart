import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/on_glass.dart' show OnGlass;
import 'package:liquid_glass_design_ui/src/row_exit.dart';

import 'scene.dart';

// Behind a row swiped aside iOS shows the page, whatever its colour, and no separator over or under it. The rows beside it keep square
// corners, and the card its round ones.
void main() {
  SceneBinding.instance;

  const page = Color(0xFF3060C0), size = Size(400, 360);
  const names = ['Bergen', 'Hobart', 'Kyoto', 'Lisbon'];
  const blue = [0x30, 0x60, 0xC0];

  Future<void> show(WidgetTester t, {bool own = true}) async {
    await ready(t, size: size);
    await t.pumpWidget(
      stage(
        size: size,
        color: page,
        Align(
          alignment: Alignment.topCenter,
          child: GlassListSection(
            children: [
              for (final name in names)
                own
                    ? GlassListRow(key: ValueKey(name), title: Text(name))
                    : SizedBox(
                        key: ValueKey(name),
                        height: 52,
                        child: Center(child: Text(name)),
                      ),
            ],
          ),
        ),
      ),
    );
  }

  void aside(WidgetTester t, String name, [AxisDirection? way]) =>
      RowExit.of(t.element(find.text(name)))!.aside = way;

  // Where [name]'s row lies.
  Rect row(WidgetTester t, String name) => t.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(RowExit)),
  );

  for (final own in [true, false]) {
    final rows = own ? "the list's rows" : 'rows of any kind';
    testWidgets('the page shows behind a row swiped aside: $rows', (t) async {
      await show(t, own: own);
      final rest = await see(t);
      for (final name in names) {
        aside(t, name, AxisDirection.left);
        final seen = await see(t), open = row(t, name);
        // Clear of the words, at both ends and in the corners.
        for (final x in [open.left + 1, open.right - 30, open.right - 1]) {
          for (final y in [open.top + 1, open.center.dy, open.bottom - 2]) {
            expect(seen.colour(Offset(x, y)), [0x30, 0x60, 0xC0], reason: name);
          }
        }
        for (final other in names) {
          if (other == name) continue;
          final beside = row(t, other);
          // White to the edge it shares with the open row, its corners and its separator there gone.
          if (beside.bottom == open.top) {
            for (final x in [beside.left + 1, beside.center.dx]) {
              expect(seen.colour(Offset(x, beside.bottom.floor() - 1)), [
                255,
                255,
                255,
              ], reason: '$other over $name');
            }
          }
          if (beside.top == open.bottom) {
            expect(
              seen.colour(Offset(beside.left + 1, beside.top.ceilToDouble())),
              [255, 255, 255],
              reason: '$other under $name',
            );
          }
        }
        aside(t, name);
        expect((await see(t)).changed(rest, by: 0), Rect.zero, reason: name);
      }
    });
  }

  testWidgets(
    'the lines over and under it are back as it closes, the page behind it goes last',
    (t) async {
      await show(t);
      final rest = await see(t), open = row(t, 'Hobart');
      // Where each line is at rest, under the start of the words.
      final lines = [
        for (final edge in [open.top, open.bottom])
          [
            for (var y = edge.floor() - 2.0; y < edge + 2; y += 1)
              Offset(open.left + 40, y),
          ].firstWhere((at) => rest.colour(at).first < 250),
      ];
      aside(t, 'Hobart', AxisDirection.left);
      var seen = await see(t);
      const white = [255, 255, 255];
      for (final line in lines) {
        expect(seen.colour(line), anyOf([white, blue]));
      }
      RowExit.of(t.element(find.text('Hobart')))!.closing = true;
      seen = await see(t);
      for (final line in lines) {
        expect(seen.colour(line), isNot(anyOf([white, blue])));
      }
      expect(seen.colour(open.centerRight - const Offset(30, 0)), blue);
    },
  );

  // A list of rows with a red and an orange action behind each.
  Widget swiping(List<String> names, {TextDirection? way}) {
    Widget list = Align(
      alignment: Alignment.topCenter,
      child: GlassListSection(
        children: [
          for (final name in names)
            GlassSwipeRow(
              key: ValueKey(name),
              fullSwipe: false,
              endActions: [
                for (final (label, color) in [
                  ('Delete', const Color(0xFFFF0000)),
                  ('Flag', const Color(0xFFFF8000)),
                ])
                  GlassSwipeAction(
                    label: label,
                    icon: const SizedBox(),
                    color: color,
                    onPressed: () {},
                  ),
              ],
              child: SizedBox(height: 52, child: Center(child: Text(name))),
            ),
        ],
      ),
    );
    if (way != null) list = Directionality(textDirection: way, child: list);
    return stage(size: size, color: page, list);
  }

  for (final way in TextDirection.values) {
    testWidgets(
      'a swipe opens the card behind the row, and closing it leaves the list as it was: ${way.name}',
      (t) async {
        await ready(t, size: size);
        await t.pumpWidget(swiping(names, way: way));
        final rest = await see(t), out = way == TextDirection.ltr ? -1.0 : 1.0;
        for (final name in names) {
          final open = row(t, name);
          // [x] in from the side the actions are at.
          Offset at(double x, double y) =>
              Offset(out < 0 ? open.right - x : open.left + x, y);
          final finger = await t.startGesture(open.center);
          await finger.moveBy(Offset(20 * out, 0));
          await t.pump();
          await finger.moveBy(Offset(30 * out, 0));
          await t.pump();
          final first = await see(t);
          // The page from the first frame, and the row still about the card's white.
          expect(first.colour(at(4, open.center.dy)), blue, reason: name);
          for (final part in first.colour(at(80, open.top + 6))) {
            expect(part, closeTo(255, 5), reason: name);
          }
          for (var i = 0; i < 4; i++) {
            await t.pump(const Duration(milliseconds: 16));
            await finger.moveBy(Offset(30 * out, 0));
          }
          await finger.up();
          await t.pumpAndSettle();
          final seen = await see(t);
          expect(seen.colour(at(4, open.center.dy)), blue, reason: name);
          // Its own card, grey, to the far side; the page in that side's corners where the card has them.
          final far = open.width - 1;
          expect(
            seen.colour(
              at(far, name == names.first ? open.bottom - 8 : open.top + 8),
            ),
            [0xE5, 0xE5, 0xEA],
            reason: name,
          );
          expect(
            seen.colour(at(far, open.top + 1)),
            name == names.first ? blue : [0xE5, 0xE5, 0xEA],
            reason: name,
          );
          expect(
            seen.colour(at(far, open.bottom - 2)),
            name == names.last ? blue : [0xE5, 0xE5, 0xEA],
            reason: name,
          );
          await t.tapAt(at(far - 40, open.center.dy));
          await t.pumpAndSettle();
          expect((await see(t)).changed(rest, by: 0), Rect.zero, reason: name);
        }
      },
    );
  }

  testWidgets('a card of one row goes whole', (t) async {
    await ready(t, size: size);
    await t.pumpWidget(
      stage(
        size: size,
        color: page,
        const GlassListSection(children: [GlassListRow(title: Text('Alone'))]),
      ),
    );
    aside(t, 'Alone', AxisDirection.left);
    final seen = await see(t), open = row(t, 'Alone');
    expect(seen.colour(open.centerRight - const Offset(30, 0)), [
      0x30,
      0x60,
      0xC0,
    ]);
  });

  testWidgets(
    "a row deleted while aside keeps the page behind it, and the row in its place isn't aside",
    (t) async {
      await ready(t, size: size);
      Widget list(List<String> names) => stage(
        size: size,
        color: page,
        Align(
          alignment: Alignment.topCenter,
          child: GlassListSection(
            children: [
              for (final name in names)
                GlassListRow(key: ValueKey(name), title: Text(name)),
            ],
          ),
        ),
      );
      await t.pumpWidget(list(names));
      aside(t, 'Hobart', AxisDirection.left);
      final open = row(t, 'Hobart');
      RowExit.swiped(t.element(find.text('Hobart')));
      await t.pumpWidget(list(['Bergen', 'Kyoto', 'Lisbon']));
      final seen = await see(t);
      expect(seen.colour(open.topRight + const Offset(-30, 4)), [
        0x30,
        0x60,
        0xC0,
      ]);
      await t.pumpAndSettle();
      final after = await see(t);
      expect(after.colour(row(t, 'Kyoto').centerRight - const Offset(30, 0)), [
        255,
        255,
        255,
      ]);
    },
  );

  // Deletes [gone], of [names], as its swipe action does and looks at every frame on its way: under its place, whose end what follows it
  // moves up with, nothing of it shows. In the middle of a row there are no words.
  Future<void> cutOff(
    WidgetTester t,
    List<String> names,
    String gone, {
    TextDirection way = TextDirection.ltr,
    bool onGlass = false,
  }) async {
    const red = Color(0xFFFF0000);
    await ready(t, size: size);
    Widget list(List<String> names) {
      final section = GlassListSection(
        footer: const Text('Under'),
        children: [
          for (final name in names)
            SizedBox(
              key: ValueKey(name),
              height: 52,
              child: ColoredBox(
                color: name == gone ? red : const Color(0x00000000),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(name),
                ),
              ),
            ),
        ],
      );
      return stage(
        size: size,
        color: page,
        Directionality(
          textDirection: way,
          child: Align(
            alignment: Alignment.topCenter,
            child: onGlass ? OnGlass(child: section) : section,
          ),
        ),
      );
    }

    final after = names.sublist(names.indexOf(gone) + 1);
    // What follows it: the next row, or the words under the group.
    double next() => after.isEmpty
        ? t.getRect(find.text('Under')).top
        : row(t, after.first).top;
    bool isRed(List<int> c) => c[0] > c[2];

    await t.pumpWidget(list(names));
    aside(
      t,
      gone,
      way == TextDirection.ltr ? AxisDirection.left : AxisDirection.right,
    );
    await t.pump();
    final open = row(t, gone), gap = next() - open.bottom;
    RowExit.swiped(t.element(find.text(gone)));
    await t.pumpWidget(list([...names]..remove(gone)));
    var between = 0;
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 30));
      final seen = await see(t), end = next() - gap;
      if (end > open.top + 4 && end < open.bottom - 4) between++;
      for (var y = open.top + 1; y < open.bottom + 30; y++) {
        final shows = isRed(seen.colour(Offset(open.center.dx, y)));
        if (y < end - 1) expect(shows, isTrue, reason: 'frame $i, at $y');
        if (y > end + 1) expect(shows, isFalse, reason: 'frame $i, at $y');
      }
    }
    expect(between, greaterThan(2));
    await t.pumpAndSettle();
    expect(find.text(gone), findsNothing);
  }

  for (final way in TextDirection.values) {
    testWidgets(
      'the last row deleted is cut off by the words under the group: ${way.name}',
      (t) => cutOff(t, names, 'Lisbon', way: way),
    );
    testWidgets(
      'the only row deleted is cut off by the words under the group: ${way.name}',
      (t) => cutOff(t, ['Bergen'], 'Bergen', way: way),
    );
  }

  testWidgets(
    'a row deleted on glass does not show through the rows after it',
    (t) => cutOff(t, names, 'Hobart', onGlass: true),
  );
}
