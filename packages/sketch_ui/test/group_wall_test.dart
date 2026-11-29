// A SketchListGroup of SketchSwipeRows keeps its frame whole. The line runs
// past every row as it runs past plain rows (the rows stand under it), and
// stays drawn over a row while it slides: held mid-swipe, settling and
// open, for the first, a middle and the last row, swiped either way, left to
// right and right to left. Nothing of a slid row or its actions shows past
// the line. The rows' paper had covered the line's inner half, so the
// group's side was one short stub per row, and a swiped row's words and its
// Remove panel ran over the frame. The line clips what the rows draw, not
// where they are tapped: a row is tapped to its box's edge.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';
import 'support/pixels.dart';

const _titles = ['Piranesi', 'Middlemarch', 'Beloved'];
const _pad = 8;

Widget _group(GlobalKey shot, {required bool swipe}) => RepaintBoundary(
  key: shot,
  child: Padding(
    padding: const EdgeInsets.all(8),
    child: SketchListGroup(
      children: [
        for (final title in _titles)
          if (swipe)
            SketchSwipeRow(
              startActions: [SketchSwipeAction(label: 'Pin', onPressed: () {})],
              endActions: [
                SketchSwipeAction(
                  label: 'Remove',
                  onPressed: () {},
                  isDestructiveAction: true,
                ),
              ],
              child: SketchListTile(
                title: Text(title),
                subtitle: const Text('A book'),
                onTap: () {},
              ),
            )
          else
            SketchListTile(
              title: Text(title),
              subtitle: const Text('A book'),
              onTap: () {},
            ),
      ],
    ),
  ),
);

// The line's pixels beside rows [top] to [bottom] (those well off both the
// page's paper and the group's on the plain group) that a row's paper or an
// action's panel covers.
List<(int, int)> _covered(
  Shot shot,
  Shot plain,
  SketchColors c, {
  required double top,
  required double bottom,
}) {
  final covers = [c.surface, c.danger, c.accent];
  return [
    for (
      var y = math.max(top.ceil(), _pad + 8);
      y < math.min(bottom.floor(), plain.height - _pad - 8);
      y++
    )
      for (final edge in [_pad, plain.width - _pad])
        for (var x = edge - 4; x <= edge + 4; x++)
          if (apart(plain.at(x, y), c.paper) > 60 &&
              apart(plain.at(x, y), c.surface) > 60 &&
              covers.any((cover) => apart(shot.at(x, y), cover) <= 8))
            (x, y),
  ];
}

// Pixels outside the line (past the group's sides, beyond the wobble and
// the overshoot) that differ from [rest].
List<(int, int)> _past(Shot shot, Shot rest) => [
  for (var y = 0; y < shot.height; y++)
    for (final x in [
      for (var x = 0; x < _pad - 4; x++) x,
      for (var x = shot.width - _pad + 4; x < shot.width; x++) x,
    ])
      if (apart(shot.at(x, y), rest.at(x, y)) > 8) (x, y),
];

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('${direction.name}: at rest the line runs past swipe rows as '
        'past plain ones', (tester) async {
      final plainKey = GlobalKey();
      await pumpSketch(
        tester,
        _group(plainKey, swipe: false),
        direction: direction,
      );
      final plain = await Shot.of(tester, plainKey);
      final swipeKey = GlobalKey();
      await pumpSketch(
        tester,
        _group(swipeKey, swipe: true),
        direction: direction,
      );
      final rest = await Shot.of(tester, swipeKey);
      // Along both sides, away from the corners, the swipe rows' group is
      // the plain rows' group, pixel for pixel.
      final off = <(int, int)>[
        for (var y = _pad + 8; y < rest.height - _pad - 8; y++)
          for (final edge in [_pad, rest.width - _pad])
            for (var x = edge - 4; x <= edge + 4; x++)
              if (apart(rest.at(x, y), plain.at(x, y)) > 8) (x, y),
      ];
      expect(off, isEmpty, reason: '${off.length} pixels of the sides differ');
    });

    for (final effects in [SketchEffects.full, SketchEffects.plain]) {
      for (final swipe in [false, true]) {
        testWidgets(
          '${direction.name}, ${effects == SketchEffects.full ? 'full' : 'plain'}'
          '${swipe ? ', swipe rows' : ''}: a row is tapped to its box\'s '
          'edge, the box a screen reader outlines',
          (tester) async {
            await pumpSketch(
              tester,
              _group(GlobalKey(), swipe: swipe),
              direction: direction,
              theme: SketchThemeData.preset(
                'blue',
                Brightness.light,
              ).copyWith(effects: effects),
            );
            // The wall clips what the rows draw, not where a finger reaches
            // them: a tap half a pixel inside a row's side, anywhere down it,
            // reaches the row.
            final missed = <String>[];
            for (final (i, title) in _titles.indexed) {
              final tile = find.ancestor(
                of: find.text(title),
                matching: find.byType(SketchListTile),
              );
              final row = tester.getRect(tile);
              final target = tester.renderObject(tile);
              for (var y = row.top + 1; y < row.bottom - 1; y += 2) {
                for (final x in [row.left + 0.5, row.right - 0.5]) {
                  final hit = tester.hitTestOnBinding(Offset(x, y));
                  if (!hit.path.any((e) => e.target == target)) {
                    missed.add(
                      'row $i at (${x.toStringAsFixed(1)}, '
                      '${y.toStringAsFixed(0)})',
                    );
                  }
                }
              }
            }
            expect(
              missed,
              isEmpty,
              reason:
                  '${missed.length} taps missed: '
                  '${missed.take(6).join(', ')}',
            );
          },
        );
      }
    }

    for (final (i, title) in _titles.indexed) {
      for (final toEnd in [true, false]) {
        testWidgets('${direction.name}: $title swiped toward the '
            '${toEnd ? 'end' : 'start'} stays inside the line', (tester) async {
          final plainKey = GlobalKey();
          await pumpSketch(
            tester,
            _group(plainKey, swipe: false),
            direction: direction,
          );
          final plain = await Shot.of(tester, plainKey);
          final colors = SketchTheme.of(tester.element(find.text(title)))
              .colors;

          final key = GlobalKey();
          await pumpSketch(
            tester,
            _group(key, swipe: true),
            direction: direction,
          );
          final rest = await Shot.of(tester, key);
          final origin = tester.getTopLeft(find.byKey(key));
          final row = tester.getRect(
            find.ancestor(
              of: find.text(title),
              matching: find.byType(SketchSwipeRow),
            ),
          );
          final top = row.top - origin.dy, bottom = row.bottom - origin.dy;
          // Toward the end is to the right in right to left.
          final rtl = direction == TextDirection.rtl;
          final dx = (toEnd != rtl) ? -64.0 : 64.0;
          final gesture = await tester.startGesture(
            row.center,
            kind: PointerDeviceKind.touch,
          );
          for (var s = 0; s < 8; s++) {
            await gesture.moveBy(Offset(dx / 8, 0));
            await tester.pump(const Duration(milliseconds: 16));
          }
          final states = <String, Shot>{
            'held mid-swipe': await Shot.of(tester, key),
          };
          await gesture.up();
          await tester.pump(const Duration(milliseconds: 40));
          states['settling'] = await Shot.of(tester, key);
          await tester.pumpAndSettle();
          states['open'] = await Shot.of(tester, key);
          for (final MapEntry(key: state, value: shot) in states.entries) {
            final covered = _covered(
              shot,
              plain,
              colors,
              top: top,
              bottom: bottom,
            );
            expect(
              covered,
              isEmpty,
              reason:
                  '$state: ${covered.length} of the line\'s pixels covered '
                  'beside the row (row $i)',
            );
            final past = _past(shot, rest);
            expect(
              past,
              isEmpty,
              reason: '$state: ${past.length} pixels past the line',
            );
          }
        });
      }
    }
  }
}
