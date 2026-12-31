// Marks drawn at once look as the canvas draws them one by one.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _side = 240;
const _ratio = 3.0;
const _black = Color(0xFF000000);

/// How dark each pixel is, 0 to 255, once [paint] has drawn on white.
Future<Float32List> _drawn(void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(_ratio)
    ..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  paint(canvas);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(_side, _side);
  final data = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return Float32List.fromList([
    for (var i = 0; i < data.lengthInBytes; i += 4) 255.0 - data.getUint8(i),
  ]);
}

/// How dark each pixel is where a mark covers what [within] says, worked out at
/// 256 places in each.
Float32List _exact(bool Function(Offset at) within) => Float32List.fromList([
  for (var y = 0; y < _side; y++)
    for (var x = 0; x < _side; x++)
      [
        for (var i = 0; i < 256; i++)
          within(
                Offset(x + (i % 16 + .5) / 16, y + (i ~/ 16 + .5) / 16) /
                    _ratio,
              )
              ? 255 / 256
              : 0.0,
      ].reduce((a, b) => a + b),
]);

/// The worst pixel, how many are off by more than a tenth, and how much more or
/// less ink there is in all, as a share of it.
(double, int, double) _apart(Float32List a, Float32List b) {
  var worst = 0.0, off = 0, more = 0.0, all = 0.0;
  for (var i = 0; i < a.length; i++) {
    final d = (a[i] - b[i]).abs();
    worst = math.max(worst, d);
    if (d > 25) off++;
    more += a[i] - b[i];
    all += b[i];
  }
  return (worst, off, more / all);
}

void main() {
  RawMarks marks() => RawMarks(pixelRatio: _ratio);

  test(
    'dots are as round and as large as circles',
    timeout: const Timeout(Duration(minutes: 2)),
    () async {
      for (final radius in [0.2, 0.5, 1.1, 2.2, 4.0, 11.0]) {
        final at = [
          for (var i = 0; i < 9; i++)
            Offset(13 + 26.13 * (i % 3), 13 + 26.37 * (i ~/ 3)),
        ];
        final right = _exact(
          (p) => at.any((center) => (p - center).distance <= radius),
        );
        final many = marks();
        for (final center in at) {
          many.addDot(center, radius);
        }
        final (worst, off, more) = _apart(
          await _drawn((canvas) => many.paint(canvas, _black)),
          right,
        );
        expect(more.abs(), lessThan(.03), reason: 'ink of dots of $radius');
        expect(worst, lessThan(60), reason: 'dots of $radius');
        expect(off, lessThan(30), reason: 'dots of $radius');
      }
    },
  );

  test(
    'lines are as wide and as soft as the canvas draws them',
    timeout: const Timeout(Duration(minutes: 2)),
    () async {
      for (final width in [0.2, 0.6, 1.0, 2.5, 6.0]) {
        for (final angle in [0.0, 0.3, math.pi / 4, 1.4]) {
          final to = Offset(math.cos(angle), math.sin(angle)) * 50;
          const from = Offset(12.3, 14.7);
          final right = _exact((p) {
            final x = (p - from).dx * to.dx / 50 + (p - from).dy * to.dy / 50;
            final y = (p - from).dy * to.dx / 50 - (p - from).dx * to.dy / 50;
            return x >= 0 && x <= 50 && y.abs() <= width / 2;
          });
          final one = marks()..addLine(from, from + to, width);
          final (worst, off, more) = _apart(
            await _drawn((canvas) => one.paint(canvas, _black)),
            right,
          );
          final what = 'a line of $width at $angle';
          expect(more.abs(), lessThan(.08), reason: 'ink of $what');
          expect(worst, lessThan(80), reason: what);
          expect(off, lessThan(8), reason: what);
        }
      }
    },
  );

  test('a ribbon that swells is as wide as it is told to be', () async {
    const center = Offset(40, 40);
    double half(double angle) => 2 + math.sin(3 * angle);
    final right = _exact((p) {
      final r = p - center;
      return (r.distance - 25).abs() <= half(r.direction);
    });
    const count = 180;
    final out = [
      for (var i = 0; i < count; i++)
        Offset.fromDirection(2 * math.pi * i / count),
    ];
    final ring = marks()
      ..addRibbon(
        [for (final o in out) center + o * 25],
        out,
        [for (final o in out) half(o.direction)],
        closed: true,
      );
    final (worst, off, more) = _apart(
      await _drawn((canvas) => ring.paint(canvas, _black)),
      right,
    );
    expect(more.abs(), lessThan(.01));
    expect(worst, lessThan(60));
    expect(off, lessThan(30));
  });

  test('however many there are, they are drawn at once', () async {
    final some = marks(), many = marks();
    for (var i = 0; i < 900; i++) {
      some.addLine(Offset(i * 0.1, 0), Offset(i * 0.1, 80), .02);
    }
    // More points than one net can count.
    var dots = 0;
    for (var y = 1.0; y < 80; y += 1.3) {
      for (var x = 1.0; x < 80; x += 1.3, dots++) {
        many.addDot(Offset(x, y), .5);
      }
    }
    int calls(RawMarks marks) {
      final canvas = TestRecordingCanvas();
      marks.paint(canvas, _black);
      final names = [
        for (final call in canvas.invocations) call.invocation.memberName,
      ];
      expect(names.toSet(), {#drawVertices});
      return names.length;
    }

    expect(calls(some), 1);
    expect(calls(many), lessThan(4));
    final ink = (await _drawn((canvas) => many.paint(canvas, _black)))
        .reduce((a, b) => a + b);
    final each = 255 * math.pi * .25 * _ratio * _ratio;
    expect(ink / (dots * each), closeTo(1, .05));
  });

  test('nothing is drawn where there is nothing', () {
    final none = marks()
      ..addDot(Offset.zero, 0)
      ..addLine(Offset.zero, Offset.zero, 2)
      ..addLine(Offset.zero, const Offset(9, 0), 0)
      ..addRibbon(const [Offset.zero], const [Offset(0, 1)], const [1]);
    final some = marks()..addDot(const Offset(5, 5), 2);
    final canvas = TestRecordingCanvas();
    none.paint(canvas, _black);
    some.paint(canvas, const Color(0x00000000));
    expect(canvas.invocations, isEmpty);
  });
}
