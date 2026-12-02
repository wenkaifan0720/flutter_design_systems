// A chosen chip's and a filled button's fill stands clear inside its brackets: on every row the brackets' ink keeps
// at least a pixel of ground from the fill (at 4x), and the gap is the same on both sides, for each preset's
// brackets, lines and control height, left to right and right to left. The brackets and the fill are painted
// apart, each into its own picture, and read from their pixels.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart';

import '../example/lib/presets/presets.dart';
import 'faces.dart';

const _scale = 4.0;

TermBracketPainter _apart(TermBracketPainter p, {required bool fill}) =>
    TermBracketPainter(
      grid: p.grid,
      color: fill ? const Color(0x00000000) : p.color,
      stroke: p.stroke,
      doubled: p.doubled,
      fill: fill ? p.fill : null,
      fillAmount: p.fillAmount,
      brackets: p.brackets,
      glyphStyle: p.glyphStyle,
      cursorShape: p.cursorShape,
      spansHeight: p.spansHeight,
      stemAt: p.stemAt,
      outline: p.outline,
      textDirection: p.textDirection,
    );

Future<(Uint8List, int, int)> _alpha(
  WidgetTester tester,
  CustomPainter painter,
  Size size,
) async {
  final w = (size.width * _scale).ceil(), h = (size.height * _scale).ceil();
  final out = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_scale);
    painter.paint(canvas, size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    final bytes = (await image.toByteData())!;
    image.dispose();
    picture.dispose();
    return Uint8List.fromList([
      for (var i = 3; i < bytes.lengthInBytes; i += 4) bytes.getUint8(i),
    ]);
  });
  return (out!, w, h);
}

/// The fewest clear columns between the brackets' ink and the fill, on the
/// start side and the end side, over every row both are on.
Future<(int, int)> _gaps(
  WidgetTester tester,
  TermBracketPainter painter,
  Size size,
) async {
  final (fill, w, h) = await _alpha(tester, _apart(painter, fill: true), size);
  final (ink, _, _) = await _alpha(tester, _apart(painter, fill: false), size);
  var left = 1 << 20, right = 1 << 20, rows = 0;
  for (var y = 0; y < h; y++) {
    int? f0, f1, b0, b1;
    for (var x = 0; x < w; x++) {
      if (fill[y * w + x] > 0) {
        f0 ??= x;
        f1 = x;
      }
    }
    if (f0 == null) continue;
    for (var x = 0; x < w; x++) {
      if (ink[y * w + x] == 0) continue;
      if (x < w / 2) {
        b0 = math.max(b0 ?? x, x);
      } else {
        b1 = math.min(b1 ?? x, x);
      }
    }
    if (b0 != null) left = math.min(left, f0 - b0 - 1);
    if (b1 != null) right = math.min(right, b1 - f1! - 1);
    if (b0 != null || b1 != null) rows++;
  }
  expect(rows, greaterThan(0), reason: 'no row with both a fill and ink');
  return (left, right);
}

List<TermBracketPainter> _painters(WidgetTester tester, Finder of) => [
  for (final w in tester.widgetList<CustomPaint>(
    find.descendant(of: of, matching: find.byType(CustomPaint)),
  ))
    if (w.painter case final TermBracketPainter p
        when p.fill != null && p.fillAmount > 0 && !p.brackets.isNone)
      p,
];

void main() {
  setUpAll(loadFaces);

  for (final p in termStylePresets) {
    for (final dir in TextDirection.values) {
      testWidgets(
        "${p.name}, ${dir.name}: a chosen chip's and a filled button's fill stands clear inside the brackets",
        (tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = const Size(800, 600);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            TermApp(
              debugShowCheckedModeBanner: false,
              theme: p.theme(Brightness.light),
              home: Directionality(
                textDirection: dir,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TermChip(
                        label: const Text('failed'),
                        selected: true,
                        onSelected: (_) {},
                      ),
                      TermButton.filled(
                        label: const Text('deploy'),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 600));
          for (final part in [find.byType(TermChip), find.byType(TermButton)]) {
            for (final painter in _painters(tester, part)) {
              final paint = find.descendant(
                of: part,
                matching: find.byWidgetPredicate(
                  (w) => w is CustomPaint && identical(w.painter, painter),
                ),
              );
              final (start, end) = await _gaps(
                tester,
                painter,
                tester.getSize(paint),
              );
              final what =
                  '${part.describeMatch(Plurality.one)}, ${painter.brackets}';
              expect(
                start,
                greaterThanOrEqualTo(1),
                reason: '$what: start side',
              );
              expect(end, greaterThanOrEqualTo(1), reason: '$what: end side');
              expect(
                (start - end).abs(),
                lessThanOrEqualTo(1),
                reason: '$what: even',
              );
            }
          }
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  // Each bracket kind, light and heavy, one line and two.
  for (final brackets in [
    TermBrackets.square,
    TermBrackets.round,
    TermBrackets.angle,
  ]) {
    for (final stroke in [1.0, 2.0]) {
      for (final lines in [1, 2]) {
        testWidgets('$brackets, stroke $stroke, $lines line(s)', (
          tester,
        ) async {
          const grid = TermGrid();
          final painter = TermBracketPainter(
            grid: grid,
            color: const Color(0xFF888888),
            stroke: stroke,
            fill: const Color(0xFF111111),
            brackets: brackets,
            spansHeight: lines > 1,
          );
          final (start, end) = await _gaps(
            tester,
            painter,
            Size(grid.cols(10), grid.lines(lines)),
          );
          expect(start, greaterThanOrEqualTo(1), reason: 'start side');
          expect(end, greaterThanOrEqualTo(1), reason: 'end side');
          expect((start - end).abs(), lessThanOrEqualTo(1), reason: 'even');
        });
      }
    }
  }
}
