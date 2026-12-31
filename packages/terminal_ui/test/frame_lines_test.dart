// A frame's and a rule's lines are drawn piece by piece. A browser draws lines
// gathered in one path on the processor, again in every frame: a page of boxes
// scrolled slowly.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart'
    show TermFramePainter, TermRulePainter;
import 'package:terminal_ui/terminal_ui.dart';

class _Recorder implements Canvas {
  final paths = <Path>[];

  @override
  void drawPath(Path path, Paint paint) => paths.add(path);

  @override
  void drawRect(Rect rect, Paint paint) {}

  @override
  void drawArc(Rect r, double from, double turn, bool center, Paint paint) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _sets = {
  'light': TermBoxSet.light,
  'heavy': TermBoxSet.heavy,
  'doubled': TermBoxSet.doubled,
  'rounded': TermBoxSet.rounded,
  'dashed': TermBoxSet.dashed,
  'dashed and rounded': TermBoxSet(
    line: TermBoxLine.dashed,
    corners: TermCorners.rounded,
  ),
};

void main() {
  const grid = TermGrid(fontSize: 15, lineHeight: 24);
  final size = Size(grid.cols(20), 6 * grid.lineHeight);
  final title = (start: grid.cols(1), end: grid.cols(9));
  final count = (start: grid.cols(1), end: grid.cols(4));

  TermFramePainter frame(TermBoxSet box, Color color) => TermFramePainter(
    grid: grid,
    color: color,
    stroke: box.weight,
    box: box,
    topGaps: [title],
    topEndGaps: [count],
  );

  for (final MapEntry(key: name, value: box) in _sets.entries) {
    test('the lines of a $name frame and rule are no path', () {
      final canvas = _Recorder();
      frame(box, const Color(0xFF000000)).paint(canvas, size);
      TermRulePainter(
        color: const Color(0xFF000000),
        stroke: box.weight,
        box: box,
        grid: grid,
        gaps: [title, count],
      ).paint(canvas, Size(size.width, grid.lineHeight));
      expect(canvas.paths, isEmpty);
    });
  }

  test('a frame is whole round its corners, open at its words and nowhere '
      'laid on twice', () async {
    final recorder = ui.PictureRecorder();
    frame(
      TermBoxSet.light,
      const Color(0x80000000),
    ).paint(Canvas(recorder), size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.ceil(), size.height.ceil());
    picture.dispose();
    addTearDown(image.dispose);
    final bytes = (await image.toByteData())!;
    int ink(double x, double y) =>
        bytes.getUint8((y.floor() * image.width + x.floor()) * 4 + 3);
    final left = grid.cellWidth / 2;
    final right = size.width - left;
    final top = grid.lineHeight / 2;
    final foot = size.height - top;
    for (final (x, y) in [
      (left, size.height / 2),
      (right, size.height / 2),
      (size.width / 2, foot),
      (grid.cols(12), top),
      (left, top),
      (right, top),
      (left, foot),
      (right, foot),
    ]) {
      // A level line lies half on each of two pixels, an upright one on one.
      final drawn = ink(x - 0.5, y - 0.5) + ink(x - 0.5, y);
      final upright = x == left || x == right;
      final corner = y == top || y == foot;
      expect(
        drawn,
        moreOrLessEquals(upright ? (corner ? 0xC0 : 0x100) : 0x80, epsilon: 3),
        reason: 'at $x, $y',
      );
    }
    expect(ink(grid.cols(5), top), 0);
    expect(ink(size.width - grid.cols(2.5), top), 0);
  });
}
