// On a wide page each pane is one stop among its neighbours: Tab finishes
// the app's bars and sidebar, then the page, its list, then the open task,
// and Shift+Tab walks the same path back. Read in one reading order, the
// panes side by side zigzagged by height (the list's search, the task's
// crumb, the list's filters, the task's tabs).
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// Liquid Glass opens a task over its list, as an iPhone and an iPad push a
/// page: the task is the page, and no list stands beside it.
const taskOverList = {'liquid_glass'};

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

const paneOrder = ['chrome', 'body', 'list', 'detail'];

void main() {
  for (final look in looks) {
    for (final (width, height) in [(1440.0, 960.0), (1024.0, 768.0)]) {
      for (final lang in [StintLanguage.en, StintLanguage.ar]) {
        testWidgets('$look at ${width.toInt()}, ${lang.name}: Tab walks '
            'each pane whole', (tester) async {
          tester.view
            ..physicalSize = Size(width, height)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final app = await tester.runAsync(
            () => studies.openStudy(
              look,
              StintLaunch(place: Place.tasks, detail: true, language: lang),
            ),
          );
          await tester.pumpWidget(app!);
          for (var i = 0; i < 4; i++) {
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
            await tester.pump(const Duration(milliseconds: 50));
            return FocusManager.instance.primaryFocus!;
          }

          // Tab until a stop comes round again: the path from it is the cycle.
          final seen = <FocusNode>[];
          final seenPanes = <String>[];
          final seenRects = <Rect>[];
          late List<Rect> rects;
          late List<FocusNode> cycle;
          late List<String> panes;
          for (var i = 0; ; i++) {
            expect(i, lessThan(400), reason: 'Tab never came round');
            final node = await step();
            final at = seen.indexOf(node);
            if (at >= 0) {
              cycle = seen.sublist(at);
              panes = seenPanes.sublist(at);
              rects = seenRects.sublist(at);
              break;
            }
            seen.add(node);
            seenPanes.add(paneOf(node));
            seenRects.add(node.rect);
          }
          // Side by side, the list and the task are panes of their own, the
          // list on the leading side.
          if (taskOverList.contains(look)) {
            expect(panes, contains('body'));
          } else if (width >= 1440) {
            expect(panes, containsAll(['list', 'detail']));
            double mid(String pane) {
              final xs = [
                for (var i = 0; i < cycle.length; i++)
                  if (panes[i] == pane) rects[i].center.dx,
              ];
              return xs.reduce((a, b) => a + b) / xs.length;
            }

            final rtl = lang == StintLanguage.ar;
            expect(
              rtl ? mid('list') > mid('detail') : mid('list') < mid('detail'),
              isTrue,
              reason: 'the list stands on the leading side of the task',
            );
          }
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
        });
      }
    }
  }
}
