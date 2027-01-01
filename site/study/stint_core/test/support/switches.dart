import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';
import 'shares.dart';
import 'words_on.dart';

// The nearest element round all of [elements].
Element? _round(List<Element> elements) {
  List<Element> over(Element element) {
    final all = <Element>[element];
    element.visitAncestorElements((up) {
      all.add(up);
      return true;
    });
    return all;
  }

  if (elements.length < 2) return null;
  final others = [
    for (final element in elements.skip(1)) over(element).toSet(),
  ];
  return over(elements.first)
      .where((up) => others.every((all) => all.contains(up)))
      .firstOrNull;
}

Rect _whole(Iterable<Rect> places) =>
    places.reduce((a, b) => a.expandToInclude(b));

double _apart(Rect a, Rect b) => [
  (a.left - b.left).abs(),
  (a.top - b.top).abs(),
  (a.width - b.width).abs(),
].reduce((a, b) => a > b ? a : b);

// A time or a count, which goes on by itself.
final _figure = RegExp(r'^[\d\s.,:/+%hm–-]+$');

/// A switch between the views of a page changes what stands under it, and nothing
/// else: from the press to the end, in every frame, the title of the page, its
/// keys, its search and the switch itself keep their place and their width, and
/// the switch stays the one it was, so that its mark goes from name to name. Both
/// ways, on a computer, a tablet and a phone.
///
/// [unless] holds what a look does otherwise on purpose: a piece of the line that
/// says it, and the reason.
void checkSwitches(
  StudioTester studio, {
  Map<String, String> unless = const {},
  List<(double, double)> windows = const [
    (2560, 1100),
    (1440, 1000),
    (834, 1194),
    (402, 874),
  ],
}) {
  const w = StintWords();
  Pattern tab(String name) => RegExp('^${RegExp.escape(name)}(\$|[,،]|\n)');
  for (final (width, height) in windows) {
    testWidgets('a switch changes only what stands under it at '
        '${width.round()}', (tester) async {
      await mouseOn(tester, width);
      final faults = <String>{};
      for (final (page, query, all) in [
        ('Tasks', 'tasks', [w.arrangementName(Arrangement.board), w.list]),
        ('Projects', 'projects', [w.projects, w.team]),
        ('Time', 'time', [w.timesheet, w.report]),
        ('a chat', 'chat&id=noor', [w.chat, w.aboutIt]),
        (
          'a project',
          'project&id=guide',
          [w.talk, w.tasks, w.files, w.aboutIt],
        ),
      ]) {
        await studio.open(tester, 'page=$query', width: width, height: height);
        final body = find.byWidgetPredicate(
          (pane) => pane is StintPane && pane.kind == StintPaneKind.body,
        );
        // The keys of the page that have one of [names]; the list at the side has some
        // of these names, too. One search for all of them: it is asked in every frame.
        Map<String, List<SemanticsNode>> keysOf(List<String> names) {
          final room = body.evaluate().isEmpty
              ? Offset.zero & tester.view.physicalSize
              : tester.getRect(body.last);
          // What belongs to the side of a page has a key there, by the same name.
          final sides = [
            for (final side
                in find
                    .byWidgetPredicate(
                      (pane) =>
                          pane is StintPane && pane.kind == StintPaneKind.side,
                    )
                    .evaluate())
              tester.getRect(find.byElementPredicate((e) => e == side)),
          ];
          final found = {for (final name in names) name: <SemanticsNode>[]};
          final said = {for (final name in names) name: tab(name)};
          for (final node in heard(tester)) {
            final data = node.getSemanticsData();
            if (!data.hasAction(SemanticsAction.tap)) continue;
            final label = (data.label.isEmpty ? data.tooltip : data.label)
                .trim();
            for (final name in names) {
              if (!label.contains(said[name]!) &&
                  !'$label: ${data.value}'.contains(said[name]!)) {
                continue;
              }
              final place = placeOf(node);
              if (room.contains(place.center) &&
                  !sides.any((side) => side.contains(place.center)) &&
                  place.height <= 64) {
                found[name]!.add(node);
              }
            }
          }
          for (final nodes in found.values) {
            nodes.sort((a, b) => placeOf(a).top.compareTo(placeOf(b).top));
          }
          return found;
        }

        final views = [
          for (final MapEntry(key: name, value: nodes) in keysOf(all).entries)
            if (nodes.isNotEmpty) name,
        ];
        // So has a bar of places over the page: the switch has all of them on one
        // line.
        Map<String, SemanticsNode> theSwitch() {
          final found = keysOf(views).values;
          bool onLine(SemanticsNode node, SemanticsNode other) =>
              (placeOf(other).center.dy - placeOf(node).center.dy).abs() < 12;
          for (final first in found.first) {
            final line = [
              for (final nodes in found)
                nodes.where((node) => onLine(node, first)).firstOrNull,
            ];
            if (line.every((node) => node != null)) {
              return {for (final (i, node) in line.indexed) views[i]: node!};
            }
          }
          return const {};
        }

        if (views.length < 2 || theSwitch().isEmpty) continue;
        for (final to in [...views.skip(1), views.first]) {
          void found(String fault) {
            final whole = '$page, to "$to": $fault';
            if (!unless.keys.any(whole.contains)) faults.add(whole);
          }

          final node = theSwitch()[to]!, place = placeOf(node);
          final keys = theSwitch().map(
            (name, key) => MapEntry(name, placeOf(key)),
          );
          bool inSwitch(String said, Rect at) =>
              views.any(
                (name) => said.toLowerCase().startsWith(name.toLowerCase()),
              ) &&
              (at.center.dy - place.center.dy).abs() < 12;
          final words = wordsOn(tester);
          final names = [
            for (final name in views)
              // Some looks draw it in capitals.
              for (final said in {name, name.toUpperCase()})
                for (final (at, element, list)
                    in words[said] ?? const <Thing>[])
                  if (keys[name]!.inflate(1).contains(at.center))
                    (element, list),
          ];
          final switched = _round([for (final (element, _) in names) element]);
          // What stands over the switch and beside it, and doesn't scroll by
          // itself: a talk may have gone on under the head.
          final before = {
            for (final MapEntry(key: said, value: things) in words.entries)
              if (!_figure.hasMatch(said))
                for (final (at, _, list) in things)
                  if (at.center.dy < place.bottom &&
                      !inSwitch(said, at) &&
                      (list == null || names.any((name) => name.$2 == list)))
                    (said, at),
          };
          tester.semantics.tap(
            find.semantics.byPredicate((other) => other == node),
          );
          for (final frame in framesOfAChange) {
            await tester.pump(frame);
            final now = wordsOn(tester);
            for (final (said, was) in before) {
              final off = [
                for (final (at, _, _) in now[said] ?? const <Thing>[])
                  _apart(at, was),
              ];
              if (off.isEmpty) {
                found('"$said" is gone');
              } else if (off.every((by) => by > 1)) {
                found('"$said" moves');
              }
            }
            final there = theSwitch().map(
              (name, key) => MapEntry(name, placeOf(key)),
            );
            if (there.isEmpty) {
              found('the switch is gone');
              continue;
            }
            if (_apart(_whole(there.values), _whole(keys.values)) > 1) {
              found('the switch changes its width');
            }
            for (final MapEntry(key: name, value: was) in keys.entries) {
              if (_apart(there[name]!, was) > 1) {
                found('"$name" of the switch moves');
              }
            }
          }
          if (switched != null && !switched.mounted) {
            found('the switch is made anew');
          }
          await settle(tester);
        }
      }
      expect(faults, isEmpty, reason: faults.join('\n'));
    }, variant: deviceAt(width));
  }
}
