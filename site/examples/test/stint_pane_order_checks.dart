// On a wide page each pane is one stop among its neighbours: Tab finishes
// the app's bars and sidebar, then the page, its list, then the open task,
// and Shift+Tab walks the same path back. Read in one reading order, the
// panes side by side zigzagged by height (the list's search, the task's
// crumb, the list's filters, the task's tabs).

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';
import 'open_plain.dart';
import '../../study/stint_core/test/support/shares.dart';

/// The panes a cycle of stops passes through, each run once, from the
/// first pane in [paneOrder].
List<String> runsOf(List<String> panes) {
  final runs = <String>[
    for (var i = 0; i < panes.length; i++)
      if (panes[i] != panes[(i - 1 + panes.length) % panes.length]) panes[i],
  ];
  if (runs.isEmpty) runs.add(panes.first);
  final first = runs.reduce(
    (a, b) => paneOrder.indexOf(a) <= paneOrder.indexOf(b) ? a : b,
  );
  final start = runs.indexOf(first);
  return [...runs.sublist(start), ...runs.sublist(0, start)];
}

/// Where a stop stands: the app's bars and sidebar (null) or a pane.
String paneOf(FocusNode node) => StintPane.of(node.context!)?.name ?? 'chrome';

const paneOrder = ['chrome', 'body', 'list', 'detail', 'side'];

void main() {
  for (final look in looks) {
    for (final (i, (width, height)) in [
      (1440.0, 960.0),
      (1024.0, 768.0),
    ].indexed) {
      for (final (j, lang) in [StintLanguage.en, StintLanguage.ar].indexed) {
        if (!half(look, i, j)) continue;
        testWidgets('$look at ${width.toInt()}, ${lang.name}: Tab walks '
            'each pane whole', (tester) async {
          tester.view
            ..physicalSize = Size(width, height)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final app = await tester.runAsync(
            () => openPlain(
              look,
              // The list: the board gives its whole width to an open task.
              StintLaunch(
                place: Place.tasks,
                detail: true,
                arrangement: Arrangement.list,
                language: lang,
              ),
            ),
          );
          await tester.pumpWidget(app!);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          // Three tasks are enough of a list: ST-109, ST-119 and ST-129.
          final search = find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is StintPane && w.kind == StintPaneKind.list,
            ),
            matching: find.byType(EditableText),
          );
          if (search.evaluate().isNotEmpty) {
            await tester.enterText(search.first, '9');
            await tester.pump(const Duration(milliseconds: 400));
          }
          Future<FocusNode> step({bool back = false}) async {
            if (back) {
              await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
            }
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            if (back) {
              await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
            }
            // Where the stops stand is laid out; nothing looks at the picture.
            await tester.pump(
              const Duration(milliseconds: 50),
              EnginePhase.layout,
            );
            return FocusManager.instance.primaryFocus!;
          }

          // Tab until a stop comes round again: the path from it is the cycle.
          final seen = <FocusNode>[];
          final seenPanes = <String>[];
          late List<FocusNode> cycle;
          late List<String> panes;
          for (var i = 0; ; i++) {
            expect(i, lessThan(400), reason: 'Tab never came round');
            final node = await step();
            final at = seen.indexOf(node);
            if (at >= 0) {
              cycle = seen.sublist(at);
              panes = seenPanes.sublist(at);
              break;
            }
            seen.add(node);
            seenPanes.add(paneOf(node));
          }
          // The widest window shows both in every design system, the other one
          // where the sidebar leaves room for it.
          expect(panes, containsAll(['detail', if (width >= 1440) 'list']));
          // Each pane is one run round the cycle, the runs in the panes'
          // order: chrome, the page, its list, the open task.
          final from = runsOf(panes);
          expect(from, [
            for (final p in paneOrder)
              if (from.contains(p)) p,
          ], reason: 'panes in Tab order: ${panes.join(' ')}');
          // Shift+Tab walks the same path back: the panes in the reverse order,
          // and each stop Tab reached in turn, back to the first. A long list
          // builds its rows as they come near, so walking back into one from
          // the task finds its last built row, not its last row: a row Tab
          // reached may be passed, never met out of turn.
          final back = <int>[];
          final backPanes = <String>[];
          for (var i = 0; ; i++) {
            expect(
              i,
              lessThan(3 * cycle.length),
              reason: 'Shift+Tab never came round',
            );
            final node = await step(back: true);
            backPanes.add(paneOf(node));
            final at = cycle.indexOf(node);
            if (at >= 0) back.add(at);
            if (at == 0) break;
          }
          for (var i = 1; i < back.length; i++) {
            expect(
              back[i],
              lessThan(back[i - 1]),
              reason:
                  'Shift+Tab met stop ${back[i]} after ${back[i - 1]} of ${cycle.length}',
            );
          }
          expect(
            runsOf(backPanes.reversed.toList()),
            runsOf(panes),
            reason: 'panes in Shift+Tab order: ${backPanes.join(' ')}',
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }, semanticsEnabled: false);
      }
    }
  }
}
