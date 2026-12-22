import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const white = Color(0xFFF2F2F7);

  Widget held(Widget child) => Localizations(
    locale: const Locale('en'),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Overlay.wrap(child: child),
  );

  Widget section(
    List<String> items, {
    void Function(int, int)? onReorder,
    Brightness brightness = Brightness.light,
  }) => stage(
    held(
      Center(
        child: SizedBox(
          width: 400,
          child: GlassReorderableSection<String>(
            header: const Text('Plan'),
            footer: const Text('Drag to put the day in order.'),
            items: items,
            labelOf: (item) => item,
            onReorder: onReorder ?? (_, _) {},
            itemBuilder: (context, item, grabber) => GlassListRow(
              key: ValueKey(item),
              title: Text(item),
              trailing: grabber,
            ),
          ),
        ),
      ),
    ),
    color: white,
    brightness: brightness,
  );

  Widget plainSection(List<String> items) => stage(
    held(
      Center(
        child: SizedBox(
          width: 400,
          child: GlassListSection(
            header: const Text('Plan'),
            footer: const Text('Drag to put the day in order.'),
            children: [
              for (final item in items)
                GlassListRow(
                  title: Text(item),
                  trailing: const SizedBox.square(dimension: 44),
                ),
            ],
          ),
        ),
      ),
    ),
    color: white,
  );

  Finder grabbers() => find.byWidgetPredicate(
    (w) =>
        w is ReorderableDragStartListener &&
        w is! ReorderableDelayedDragStartListener,
  );

  testWidgets(
    'it stands where a list section of the same rows stands, a grabber at the end of each row',
    (t) async {
      await ready(t);
      const items = ['Proof the map', 'Frame the prints', 'Pack the table'];
      await t.pumpWidget(plainSection(items));
      final header = t.getRect(find.text('Plan')),
          footer = t.getRect(find.text('Drag to put the day in order.'));
      final rows = [for (final item in items) t.getRect(find.text(item))];
      final plain = await see(t);
      await t.pumpWidget(section(items));
      expect(t.getRect(find.text('Plan')), header);
      expect(t.getRect(find.text('Drag to put the day in order.')), footer);
      expect([for (final item in items) t.getRect(find.text(item))], rows);
      expect(grabbers(), findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        final grabber = t.getRect(grabbers().at(i)),
            row = t.getRect(find.byType(GlassListRow).at(i));
        expect(grabber.center.dy, closeTo(row.center.dy, .5));
        expect(row.right - grabber.right, lessThan(24));
      }
      // The card, its corners and its separators as the section's: only the grabbers differ.
      final seen = await see(t);
      final changed = seen.changed(plain);
      expect(changed.left, greaterThan(300), reason: '${seen.changed(plain)}');
    },
  );

  testWidgets('a row dragged by its grabber moves', (t) async {
    await ready(t);
    final moves = <(int, int)>[];
    await t.pumpWidget(
      section(['a', 'b', 'c'], onReorder: (from, to) => moves.add((from, to))),
    );
    final step =
        t.getCenter(find.text('b')).dy - t.getCenter(find.text('a')).dy;
    final drag = await t.startGesture(t.getCenter(grabbers().first));
    await t.pump(kLongPressTimeout);
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(Offset(0, step * 1.2 / 6));
      await t.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    await t.pumpAndSettle();
    expect(moves, [(0, 1)]);
  });

  testWidgets('a finger that rests on a row lifts it, on a shadow', (t) async {
    await ready(t);
    final moves = <(int, int)>[];
    await t.pumpWidget(
      section(['a', 'b', 'c'], onReorder: (from, to) => moves.add((from, to))),
    );
    final rest = await see(t);
    final row = t.getRect(find.byType(GlassListRow).at(1));
    final drag = await t.startGesture(t.getCenter(find.text('b')));
    await t.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await drag.moveBy(const Offset(0, 6));
    await t.pump(const Duration(milliseconds: 300));
    final lifted = await see(t);
    // It stands alone: no separator under it.
    final proxy = t.getRect(find.byType(GlassListRow).last);
    expect(lifted.colour(Offset(proxy.center.dx, proxy.bottom - .5)), [
      255,
      255,
      255,
    ]);
    // Its words are at 81 %, as on iPhone. (The test's font draws each letter as a block of the words' colour.)
    expect(
      lifted.colour(t.getCenter(find.text('b').last)),
      everyElement(inInclusiveRange(40, 56)),
    );
    // Under the lifted row, the next one is shaded. (The test's pictures draw a shadow with a hard edge, so look just under it.)
    final under = Offset(proxy.center.dx, proxy.bottom + .75);
    expect(lifted.at(under), lessThan(rest.at(under) - 4));
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(Offset(0, row.height * 1.2 / 6));
      await t.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    await t.pumpAndSettle();
    expect(moves, [(1, 2)]);
  });

  testWidgets('Alt and an arrow move the row the keyboard is in', (t) async {
    await ready(t);
    final moves = <(int, int)>[];
    var items = ['a', 'b', 'c'];
    await t.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => section(
          items,
          onReorder: (from, to) {
            moves.add((from, to));
            final next = [...items];
            setState(() => items = next..insert(to, next.removeAt(from)));
          },
        ),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await t.pumpAndSettle();
    expect(moves.single, (0, 1));
    expect(items, ['b', 'a', 'c']);
  });

  testWidgets(
    'a screen reader hears each grabber, and each row can move up or down',
    (t) async {
      final semantics = t.ensureSemantics();
      await ready(t);
      await t.pumpWidget(section(['a', 'b', 'c']));
      expect(find.bySemanticsLabel(RegExp('Reorder')), findsNWidgets(3));
      final middle = t.getSemantics(find.byType(GlassListRow).at(1));
      final actions = <String>{};
      void visit(SemanticsNode node) {
        for (final a
            in node.getSemanticsData().customSemanticsActionIds ??
                const <int>[]) {
          actions.add(CustomSemanticsAction.getAction(a)!.label!);
        }
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      for (
        SemanticsNode? n = middle;
        n != null && actions.isEmpty;
        n = n.parent
      ) {
        visit(n);
      }
      expect(actions, containsAll(['Move up', 'Move down']));
      semantics.dispose();
    },
  );

  testWidgets('the card is round at its corners, in light and dark', (t) async {
    await ready(t);
    for (final (brightness, card) in [
      (Brightness.light, [255, 255, 255]),
      (Brightness.dark, [28, 28, 30]),
    ]) {
      await t.pumpWidget(section(['a', 'b'], brightness: brightness));
      await t.pumpAndSettle();
      final seen = await see(t),
          first = t.getRect(find.byType(GlassListRow).first);
      expect(seen.colour(first.topLeft + const Offset(1, 1)), [
        242,
        242,
        247,
      ], reason: '$brightness corner');
      expect(
        seen.colour(first.topLeft + const Offset(30, 2)),
        card,
        reason: '$brightness card',
      );
    }
  });

  testWidgets('in dark a lifted row lies a little darker than its card', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(section(['a', 'b', 'c'], brightness: Brightness.dark));
    final rest = await see(t);
    final row = t.getRect(find.byType(GlassListRow).at(1));
    final drag = await t.startGesture(t.getCenter(find.text('b')));
    await t.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await t.pump(const Duration(milliseconds: 300));
    final lifted = await see(t);
    final proxy = t.getRect(find.byType(GlassListRow).last),
        inside = Offset(proxy.left + 6, proxy.center.dy);
    final card = rest.colour(Offset(row.left + 6, row.center.dy)),
        fill = lifted.colour(inside);
    for (var i = 0; i < 3; i++) {
      expect(
        fill[i],
        inInclusiveRange((card[i] * .74).round(), (card[i] * .84).round()),
      );
    }
    await drag.up();
    await t.pumpAndSettle();
  });
}
