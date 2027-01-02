import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';

/// Where what is painted round [words] begins and ends on their line, whatever
/// a look draws a field with: the outermost places by [column]'s two sides
/// where the picture changes from one pixel to the next. A shadow changes
/// little by little, and doesn't count. A scroll bar of the talk, [bar] wide,
/// stands at the end of [column].
Future<(double, double)> paintedRound(
  WidgetTester tester,
  Rect words,
  Rect column, {
  double wider = 0,
  double bar = 0,
}) async {
  final view = tester.binding.renderViews.first, size = view.size;
  final wide = size.width.toInt(), y = words.center.dy.round();
  final data = await tester.runAsync(() async {
    // The layer the frame just painted, as a golden file's matcher takes it.
    // ignore: invalid_use_of_protected_member
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & size);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  final pixels = Uint8List.sublistView(data!);
  bool changes(int x) {
    if (x < 1 || x >= wide) return false;
    final at = (y * wide + x) * 4;
    return [
      for (var i = 0; i < 3; i++) (pixels[at + i] - pixels[at - 4 + i]).abs(),
    ].any((step) => step >= 6);
  }

  // Further out may stand what divides the talk from its neighbour, and outside
  // the page what stands beside it. A field known to be [wider] begins there, and
  // may stand in a frame close round it.
  int beyond(double wider) => math.max(10, wider.round() + 6);
  List<Rect> panes(StintPaneKind kind) => [
    for (final pane
        in find
            .byWidgetPredicate((pane) => pane is StintPane && pane.kind == kind)
            .evaluate())
      tester.getRect(find.byElementPredicate((element) => element == pane)),
  ];
  // A talk in a window of its own may stand half over the page and half past it.
  final page =
      panes(StintPaneKind.side)
          .where((pane) => pane.contains(words.center))
          .lastOrNull ??
      panes(StintPaneKind.body).last;
  var left = math.max(
    column.left.round() - beyond(wider),
    page.left.round() + 1,
  );
  while (left < words.left && !changes(left)) {
    left++;
  }
  var right = math.min(
    column.right.round() + beyond(wider + bar),
    page.right.round() - 1,
  );
  while (right > words.right && !changes(right)) {
    right--;
  }
  return (left.toDouble(), right.toDouble());
}

/// The column of the talk on the page: that of its messages, not that of its
/// field.
Rect talkColumn(WidgetTester tester) {
  final columns = find.byType(TalkColumn);
  for (var i = 0; i < columns.evaluate().length; i++) {
    final column = columns.at(i);
    if (find
        .descendant(of: column, matching: find.byType(EditableText))
        .evaluate()
        .isNotEmpty) {
      continue;
    }
    return tester.getRect(
      find.descendant(of: column, matching: find.byType(ConstrainedBox)).first,
    );
  }
  throw StateError('no talk on the page');
}

/// The field begins and ends where what is said over it does: in a chat, in a
/// project's room and under a task. [inset] holds the widths at which a look's
/// stands further in, by how much, and why; [taskInset] the same under a task,
/// where the field may stand in a frame of its own. [soft] is for a look whose
/// keys are shaded without an edge. A light round the field may shine past its
/// edges as far as [glow], with the reason. At the widths in [bar] the talk ends
/// at a scroll bar of that width, over which the field runs.
void checkFieldEdges(
  StudioTester studio, {
  bool soft = false,
  Map<int, (double by, String why)> inset = const {},
  Map<int, (double by, String why)>? taskInset,
  (double by, String why) glow = const (0, ''),
  Map<int, double> bar = const {},
}) {
  const w = StintWords();
  for (final width in [402.0, 834.0, 1440.0, 1920.0]) {
    testWidgets('a field is as wide as what is said over it at '
        '${width.round()}', (tester) async {
      final faults = <String>[];
      await mouseOn(tester, width);
      for (final page in ['chat&id=quill', 'project&id=guide', 'comments']) {
        final task = page == 'comments';
        final insets = task ? taskInset ?? inset : inset;
        final (by, why) = insets[width.round()] ?? (0.0, '');
        final over = task ? 0.0 : bar[width.round()] ?? 0;
        await studio.open(
          tester,
          'page=$page',
          width: width,
          height: task ? 2400 : 900,
        );
        final field = task
            ? entryNamed(tester, w.writeComment)
            : find.byType(EditableText).last;
        final column = task
            ? tester.getRect(find.byWidgetPredicate((w) => w is TaskThread))
            : talkColumn(tester);
        final (left, right) = await paintedRound(
          tester,
          tester.getRect(field),
          column,
          wider: math.max(0, -by),
          bar: over,
        );
        // Where nothing is drawn at its ends, its own place begins its line, and
        // the key beside it ends it.
        final starts = !soft
            ? left
            : [
                left,
                for (final node in heard(tester))
                  if (node.getSemanticsData().flagsCollection.isTextField)
                    if (placeOf(node) case final own
                        when own
                            .inflate(1)
                            .contains(tester.getRect(field).center))
                      own.left,
              ].reduce(math.min);
        final ends = !soft
            ? right
            : [
                right,
                for (final node in heard(tester))
                  if (placeOf(node) case final key
                      when key.width < 80 &&
                          (key.center.dy - tester.getRect(field).center.dy)
                                  .abs() <
                              12)
                    key.right,
              ].reduce(math.max);
        // Half a pixel can't be painted, and a light is no edge.
        double edge(double at) => at < 0 && at >= -glow.$1 ? 0 : at;
        final before = edge(starts - column.left.round());
        final after = edge(column.right.round() - ends) + over;
        if ((before - by).abs() > 1 || (after - by).abs() > 1) {
          faults.add(
            '$page at ${width.round()}: $before in at its start and $after at '
            'its end${by == 0 ? '' : ', not $by ($why)'}',
          );
        }
      }
      expect(faults, isEmpty, reason: faults.join('\n'));
    }, variant: deviceAt(width));
  }
}
