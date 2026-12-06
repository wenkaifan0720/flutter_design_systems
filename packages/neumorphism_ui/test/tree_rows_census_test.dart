// C1 (family 1.0, addendum 2): a tree's rows at depth 0, 1 and 2 stand at one height with one inner padding; the
// indent moves only where the words start (a child's start right of its parent's), and a row's highlight spans the
// row as a top row's does, a clear gap from its neighbours'. Every state (the pointer's, the keyboard's place, chosen,
// chosen with the keyboard on it), by day and by night, left to right and right to left, at 100% and 200% text. The
// rects are printed (TREECENSUS) for the READY.
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTree;
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/panel.dart';

const _labels = ['Home', 'Kitchen', 'Pantry'];

RawTreeController<String> _tree() => RawTreeController<String>(
  roots: const ['Home'],
  expanded: const ['Home', 'Kitchen'],
  childrenOf: (n) => switch (n) {
    'Home' => const ['Kitchen'],
    'Kitchen' => const ['Pantry'],
    _ => const [],
  },
);

/// The row's own paint (its highlight): the widest CustomPaint round its words inside the tree.
CustomPaint _row(WidgetTester tester, String label) {
  final paints = tester.widgetList<CustomPaint>(
    find.ancestor(
      of: find.text(label),
      matching: find.descendant(
        of: find.byType(RawTree<String>),
        matching: find.byType(CustomPaint),
      ),
    ),
  );
  return paints.reduce(
    (a, b) =>
        tester.getSize(find.byWidget(a)).width >=
            tester.getSize(find.byWidget(b)).width
        ? a
        : b,
  );
}

Rect _rect(WidgetTester tester, Widget w) => tester.getRect(find.byWidget(w));

Map<String, Object> _json(Rect r) => {
  'l': r.left,
  't': r.top,
  'w': r.width,
  'h': r.height,
};

void main() {
  for (final dark in [false, true]) {
    for (final dir in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        final mode = dark ? 'night' : 'day';
        final name = '$mode, ${dir.name}, ${(scale * 100).round()}%';
        testWidgets('tree rows at depth 0, 1 and 2: $name', (tester) async {
          tester.view.physicalSize = const Size(1024, 700);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final previous = FocusManager.instance.highlightStrategy;
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.alwaysTraditional;
          addTearDown(() => FocusManager.instance.highlightStrategy = previous);
          // A fresh tree on a fresh app for each look taken: no state carries from one to the next.
          Future<RawTreeController<String>> mount() async {
            final tree = _tree();
            addTearDown(tree.dispose);
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              NeumorphicApp(
                brightness: dark ? Brightness.dark : Brightness.light,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: Directionality(textDirection: dir, child: child!),
                ),
                home: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 360,
                    child: NeumorphicTreeView<String>(
                      controller: tree,
                      labelOf: (n) => n,
                      semanticLabel: 'Rooms',
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            return tree;
          }

          var tree = await mount();
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: const Offset(1000, 690));
          addTearDown(mouse.removePointer);

          // At rest: one height, one highlight span, the words stepping in.
          final rows = [
            for (final l in _labels) _rect(tester, _row(tester, l)),
          ];
          final words = [for (final l in _labels) tester.getRect(find.text(l))];
          for (var d = 1; d < 3; d++) {
            expect(
              rows[d].height,
              closeTo(rows[0].height, .5),
              reason: 'depth $d height, $name',
            );
            expect(
              rows[d].left,
              closeTo(rows[0].left, .5),
              reason: 'depth $d highlight start, $name',
            );
            expect(
              rows[d].width,
              closeTo(rows[0].width, .5),
              reason: 'depth $d highlight span, $name',
            );
            // The words' padding above and below inside the row is the top row's.
            expect(
              words[d].top - rows[d].top,
              closeTo(words[0].top - rows[0].top, .5),
              reason: 'depth $d inner padding, $name',
            );
            final inward = dir == TextDirection.ltr
                ? words[d].left - words[d - 1].left
                : words[d - 1].right - words[d].right;
            expect(
              inward,
              greaterThanOrEqualTo(16),
              reason: 'depth $d words start inside depth ${d - 1}, $name',
            );
            // A clear gap between one row's highlight and the next.
            expect(
              rows[d].top - rows[d - 1].bottom,
              greaterThanOrEqualTo(4),
              reason: 'gap above depth $d, $name',
            );
          }

          final census = <Map<String, Object>>[];
          for (var d = 0; d < 3; d++) {
            final label = _labels[d];
            for (final state in [
              'hover',
              'focus',
              'selected',
              'selected+focus',
            ]) {
              await mouse.moveTo(const Offset(1000, 690));
              tree = await mount();
              if (state.startsWith('selected')) {
                tree.select(label);
                await tester.pumpAndSettle();
              }
              if (state == 'hover') {
                await mouse.moveTo(tester.getCenter(find.text(label)));
              }
              if (state.endsWith('focus')) {
                // The tree is one keyboard stop: Tab reaches it (at the chosen row, else the first), arrows walk it.
                await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                await tester.pumpAndSettle();
                final at = tree.selected.isEmpty
                    ? 0
                    : _labels.indexOf(tree.selected.first);
                for (var i = at; i < d; i++) {
                  await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
                  await tester.pump();
                }
                for (var i = d; i < at; i++) {
                  await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
                  await tester.pump();
                }
              }
              await tester.pumpAndSettle();
              final paint = _row(tester, label);
              final row = _rect(tester, paint);
              final text = tester.getRect(find.text(label));
              final drawn = paint.painter?.runtimeType.toString() ?? 'none';
              final lifted = paint.foregroundPainter != null;
              census.add({
                'depth': d,
                'state': state,
                'row': _json(row),
                'words': _json(text),
                'painter': drawn,
                'focusLift': lifted,
              });
              expect(
                row.height,
                closeTo(rows[0].height, .5),
                reason: '$state depth $d height, $name',
              );
              expect(
                row.left,
                closeTo(rows[0].left, .5),
                reason: '$state depth $d highlight start, $name',
              );
              expect(
                row.width,
                closeTo(rows[0].width, .5),
                reason: '$state depth $d highlight span, $name',
              );
              switch (state) {
                case 'hover':
                  expect(
                    paint.painter,
                    isA<NeumorphicPanelRowRaise>(),
                    reason: '$state depth $d, $name',
                  );
                case 'focus':
                  expect(lifted, isTrue, reason: '$state depth $d, $name');
                default:
                  expect(
                    paint.painter,
                    isA<NeumorphicPanelRowRelief>(),
                    reason: '$state depth $d, $name',
                  );
                  if (state == 'selected+focus') {
                    expect(lifted, isTrue, reason: '$state depth $d, $name');
                  }
              }
            }
          }
          debugPrint(
            'TREECENSUS ${jsonEncode({
              'case': name,
              'rest': [for (final r in rows) _json(r)],
              'states': census,
            })}',
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
