// Each part in each state is drawn and compared, pixel by pixel, with the
// drawing in drawings.dart.

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';
import 'drawings.dart';
import 'parts.dart';

/// The colours of a picture, 0xRRGGBB, row by row.
class _Pixels {
  _Pixels(this.width, this.colors);

  /// Reads a row such as '3 * ece9d8:4 003c74'.
  factory _Pixels.read(List<String> drawing) {
    final rows = <List<int>>[];
    for (final line in drawing) {
      final parts = line.split(' * ');
      final row = [
        for (final run in parts.last.split(' '))
          if (run.split(':') case [final color, ...final count])
            ...List.filled(
              count.isEmpty ? 1 : int.parse(count.single),
              int.parse(color, radix: 16),
            ),
      ];
      for (var i = parts.length == 1 ? 1 : int.parse(parts.first); i > 0; i--) {
        rows.add(row);
      }
    }
    return _Pixels(rows.first.length, [for (final row in rows) ...row]);
  }

  static Future<_Pixels> of(
    WidgetTester tester,
    RenderRepaintBoundary boundary,
    double ratio,
  ) async => (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: ratio);
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final width = image.width, count = width * image.height;
    image.dispose();
    return _Pixels(width, [
      for (var i = 0; i < count; i++) data.getUint32(i * 4) >> 8,
    ]);
  }))!;

  final int width;
  final List<int> colors;

  int get height => colors.length ~/ width;

  int at(int x, int y) => colors[y * width + x];

  /// Every pixel as the mean of [block] times [block] of them.
  _Pixels shrunk(int block) => _Pixels(width ~/ block, [
    for (var y = 0; y < height ~/ block; y++)
      for (var x = 0; x < width ~/ block; x++)
        _mean(x * block, y * block, block),
  ]);

  int _mean(int left, int top, int block) {
    var color = 0;
    for (final shift in const [16, 8, 0]) {
      var sum = 0;
      for (var y = top; y < top + block; y++) {
        for (var x = left; x < left + block; x++) {
          sum += (at(x, y) >> shift) & 0xff;
        }
      }
      color |= (sum / (block * block)).round() << shift;
    }
    return color;
  }

  /// The places where a channel differs from [other] by more than [by].
  List<String> differing(_Pixels other, int by) => [
    for (var i = 0; i < colors.length; i++)
      if (_far(colors[i], other.colors[i]) > by)
        '${i % width},${i ~/ width}: ${_hex(colors[i])} for '
            '${_hex(other.colors[i])}',
  ];
}

int _far(int a, int b) => [
  for (final shift in const [16, 8, 0])
    (((a >> shift) & 0xff) - ((b >> shift) & 0xff)).abs(),
].reduce((a, b) => a > b ? a : b);

String _hex(int color) => color.toRadixString(16).padLeft(6, '0');

void main() {
  test('drawings.dart has every part', () {
    expect(drawings.keys, parts.keys);
  });

  for (final MapEntry(key: name, value: part) in parts.entries) {
    for (final ratio in const [1.0, 1.25]) {
      testWidgets('$name at $ratio', (tester) async {
        final drawn = await _Pixels.of(
          tester,
          await drawPart(tester, part, ratio),
          ratio,
        );
        final drawing = _Pixels.read(drawings[name]!);
        expect(drawn.width, drawing.width);
        // A row of colours may come out one step off on another computer.
        expect(drawn.differing(drawing, 2), isEmpty);
      }, variant: desktop);
    }

    for (final ratio in const [1.5, 2.0, 3.0]) {
      testWidgets('$name at $ratio', (tester) async {
        final block = ratio.round();
        final drawn = await _Pixels.of(
          tester,
          await drawPart(tester, part, ratio),
          ratio,
        );
        final drawing = _Pixels.read(drawings[name]!);
        final shrunk = drawn.shrunk(block);
        // Only round corners and slanting edges differ, which are smooth here: a
        // dot of a black tick is half covered.
        expect(shrunk.differing(drawing, 144), isEmpty);
        expect(
          shrunk.differing(drawing, 16).length,
          lessThan(drawing.colors.length / 5),
        );
      }, variant: desktop);
    }
  }

  for (final ratio in const [1.25, 1.5, 1.75, 2.0, 2.5, 3.0]) {
    testWidgets('lines are sharp at $ratio, and the colours smooth', (
      tester,
    ) async {
      final block = ratio.round();
      final part = parts['button']!;
      final drawn = await _Pixels.of(
        tester,
        await drawPart(tester, part, ratio),
        ratio,
      );
      const line = 0x003c74;
      final x = part.size.width ~/ 2 * block, y = part.size.height ~/ 2 * block;
      expect(
        [for (var i = 0; i < 8 * block; i++) drawn.at(i, y) == line],
        [for (var i = 0; i < 8 * block; i++) i ~/ block == 5],
      );
      expect(
        [for (var i = 0; i < 8 * block; i++) drawn.at(x, i) == line],
        [for (var i = 0; i < 8 * block; i++) i ~/ block == 5],
      );
      // From one row of the face to the next there is no step for the eye.
      final face = [
        for (var i = 7 * block; i < 20 * block; i++) drawn.at(8 * block, i),
      ];
      for (var i = 1; i < face.length; i++) {
        expect(_far(face[i - 1], face[i]), lessThanOrEqualTo(5));
      }
    }, variant: desktop);
  }

  testWidgets('a tick is the same where the text runs from right to left', (
    tester,
  ) async {
    Future<List<bool>> tick(TextDirection direction) async {
      final drawn = await _Pixels.of(
        tester,
        await drawPart(
          tester,
          parts['checkbox.checked']!,
          1,
          textDirection: direction,
        ),
        1,
      );
      return [for (final color in drawn.colors) color == 0x21a121];
    }

    final ltr = await tick(TextDirection.ltr);
    expect(ltr, contains(true));
    expect(await tick(TextDirection.rtl), ltr);
  }, variant: desktop);
}
