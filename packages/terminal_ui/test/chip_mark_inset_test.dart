// A chosen chip's mark stands as far in from its fill as its words' end does: the clear ground between the fill's
// start edge and the mark equals the ground between the words and the fill's end edge (within a logical pixel),
// for each preset by day and by night, left to right and right to left; and a chip is as wide chosen as not.
// The chip is shot at 4x and read from its pixels: the fill is the run of the fill's colour on each row, the ink
// whatever breaks that run inside it.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart';

import '../example/lib/presets/presets.dart';
import 'faces.dart';

const _scale = 4.0;

Future<(Uint8List, int, int)> _shot(
  WidgetTester tester,
  Finder boundary,
) async {
  final box = tester.renderObject<RenderRepaintBoundary>(boundary);
  return (await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: _scale);
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    final out = (
      Uint8List.fromList(bytes.buffer.asUint8List()),
      image.width,
      image.height,
    );
    image.dispose();
    return out;
  }))!;
}

/// The clear ground, in logical pixels, between the fill's start edge and the
/// first ink inside it, and between the last ink and the fill's end edge.
(double, double) _insets(Uint8List rgba, int w, int h, Color fill) {
  final fr = (fill.r * 255).round(),
      fg = (fill.g * 255).round(),
      fb = (fill.b * 255).round();
  bool isFill(int x, int y) {
    final i = (y * w + x) * 4;
    // Opaque only: a bracket's faint edge over clear ground is no fill.
    return rgba[i + 3] > 250 &&
        (rgba[i] - fr).abs() +
                (rgba[i + 1] - fg).abs() +
                (rgba[i + 2] - fb).abs() <=
            24;
  }

  int? f0, f1, i0, i1;
  for (var y = 0; y < h; y++) {
    int? r0, r1;
    var count = 0;
    for (var x = 0; x < w; x++) {
      if (!isFill(x, y)) continue;
      r0 ??= x;
      r1 = x;
      count++;
    }
    // A row of the fill, not a stray pixel of its colour.
    if (r0 == null || count < w / 4) continue;
    f0 = math.min(f0 ?? r0, r0);
    f1 = math.max(f1 ?? r1!, r1!);
    for (var x = r0 + 1; x < r1; x++) {
      if (isFill(x, y)) continue;
      i0 = math.min(i0 ?? x, x);
      i1 = math.max(i1 ?? x, x);
    }
  }
  expect(f0, isNotNull, reason: 'no fill');
  expect(i0, isNotNull, reason: 'no ink inside the fill');
  return ((i0! - f0!) / _scale, (f1! - i1!) / _scale);
}

void main() {
  setUpAll(loadFaces);

  for (final p in termStylePresets) {
    for (final brightness in Brightness.values) {
      for (final dir in TextDirection.values) {
        testWidgets(
          "${p.name}, ${brightness.name}, ${dir.name}: a chosen chip's mark stands in from its fill as its words' end does",
          (tester) async {
            tester.view.devicePixelRatio = 2;
            tester.view.physicalSize = const Size(800, 600);
            addTearDown(tester.view.reset);
            const chosen = ValueKey('chosen');
            await tester.pumpWidget(
              TermApp(
                debugShowCheckedModeBanner: false,
                theme: p.theme(brightness),
                home: Directionality(
                  textDirection: dir,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RepaintBoundary(
                          key: chosen,
                          child: TermChip(
                            label: const Text('failed'),
                            selected: true,
                            onSelected: (_) {},
                          ),
                        ),
                        TermChip(
                          label: const Text('passed'),
                          selected: false,
                          onSelected: (_) {},
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 600));
            final painter = tester
                .widgetList<CustomPaint>(
                  find.descendant(
                    of: find.byKey(chosen),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .map((w) => w.painter)
                .whereType<TermBracketPainter>()
                .single;
            final (rgba, w, h) = await _shot(tester, find.byKey(chosen));
            final (start, end) = _insets(rgba, w, h, painter.fill!);
            final what =
                '${p.name} ${brightness.name} ${dir.name}: start $start, end $end';
            expect(
              start,
              greaterThanOrEqualTo(1),
              reason: '$what: the mark touches the fill',
            );
            expect(
              end,
              greaterThanOrEqualTo(1),
              reason: '$what: the words touch the fill',
            );
            expect(
              (start - end).abs(),
              lessThanOrEqualTo(1),
              reason: '$what: uneven',
            );
            expect(
              tester.getSize(find.byType(TermChip).first).width,
              tester.getSize(find.byType(TermChip).last).width,
              reason: 'a chip as wide chosen as not (failed and passed are six letters each)',
            );
            await tester.pumpWidget(const SizedBox());
          },
        );
      }
    }
  }
}
