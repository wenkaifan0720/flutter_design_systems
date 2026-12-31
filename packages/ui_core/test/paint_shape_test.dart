// A shape drawn as a net of points looks as the canvas draws its outline.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/soft_shadow.dart' show debugShapesAsNets;
import 'package:ui_core/ui_core.dart';

const _side = 330;
const _rect = Rect.fromLTWH(7.3, 9.6, 88, 40);
const _ink = Color(0xFF203050);

Future<Uint8List> _shot(void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(3)
    ..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  paint(canvas);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(_side, _side);
  final data = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return data.buffer.asUint8List();
}

/// How much paper shows at each pixel, 0 to 255: drawn eight times as large by the
/// canvas's own means, and averaged.
Future<Float64List> _exact(void Function(Canvas canvas) paint) async {
  const by = 8;
  final recorder = ui.PictureRecorder();
  paint(
    Canvas(recorder)
      ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
      ..scale(3.0 * by),
  );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(_side * by, _side * by);
  final large = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  final red = Float64List(_side * _side);
  for (var y = 0; y < _side * by; y++) {
    for (var x = 0; x < _side * by; x++) {
      red[y ~/ by * _side + x ~/ by] +=
          large.getUint8((y * _side * by + x) * 4) / (by * by);
    }
  }
  return red;
}

double _furthest(Uint8List drawn, Float64List exact) {
  var most = 0.0;
  for (final (i, red) in exact.indexed) {
    most = math.max(most, (drawn[i * 4] - red).abs());
  }
  return most;
}

/// The worst channel of all pixels, and how many pixels are off by over 24.
(int, int) _apart(Uint8List a, Uint8List b) {
  var worst = 0, off = 0;
  for (var i = 0; i < a.length; i += 4) {
    var most = 0;
    for (var k = 0; k < 3; k++) {
      most = math.max(most, (a[i + k] - b[i + k]).abs());
    }
    worst = math.max(worst, most);
    if (most > 24) off++;
  }
  return (worst, off);
}

const _shapes = <String, ShapeBorder>{
  'continuous corners': RawCornerBorder(
    style: RawCornerStyle.continuous,
    borderRadius: BorderRadius.all(Radius.circular(14)),
  ),
  'cut corners': BeveledRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  ),
  'a superellipse': RoundedSuperellipseBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
};

List<Symbol> _calls(ShapeBorder shape, Paint paint) {
  final canvas = TestRecordingCanvas();
  paintShape(canvas, shape, _rect, paint);
  return [
    for (final call in canvas.invocations)
      if (!const {
        #save,
        #translate,
        #restore,
      }.contains(call.invocation.memberName))
        call.invocation.memberName,
  ];
}

void main() {
  tearDown(() => debugShapesAsNets = false);

  for (final MapEntry(key: name, value: shape) in _shapes.entries) {
    for (final (what, paint) in [
      ('filled', () => Paint()..color = _ink),
      ('thin', () => Paint()..color = _ink.withValues(alpha: .4)),
      (
        'with a gradient',
        () =>
            Paint()
              ..shader = const LinearGradient(colors: [_ink, Color(0xFFE08040)])
                  .createShader(_rect),
      ),
      for (final width in [0.5, 1.0, 3.0])
        (
          'a line of $width',
          () => Paint()
            ..color = _ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = width,
        ),
    ]) {
      test('$name, $what', () async {
        debugShapesAsNets = true;
        expect(_calls(shape, paint()), [#drawVertices]);
        final (worst, off) = _apart(
          await _shot((canvas) => paintShape(canvas, shape, _rect, paint())),
          await _shot(
            (canvas) => canvas.drawPath(shape.getOuterPath(_rect), paint()),
          ),
        );
        // Both are off an exact outline, the canvas's own by up to 50 of 255. What is
        // off by more here is a pixel that a processor paints twice: see soft_shadow_test.
        expect(worst, lessThan(90));
        expect(off, lessThan(200));
      });
    }
  }

  for (final MapEntry(key: name, value: shape) in _shapes.entries) {
    test('$name: the edge is where the outline is', () async {
      void paint(Canvas canvas) =>
          paintShape(canvas, shape, _rect, Paint()..color = _ink);
      final exact = await _exact(paint);
      debugShapesAsNets = true;
      // A tenth of a pixel is 22.
      expect(_furthest(await _shot(paint), exact), lessThan(32));
    });

    for (final by in const [Offset(0, 3), Offset(0, -1), Offset(0, .4)]) {
      test('$name: a hard shade inside it, by ${by.dy}', () async {
        // On whole pixels: at half ones the canvas covers the edge twice, by the clip
        // and by the shade, and a net once.
        const box = Rect.fromLTWH(7, 9, 88, 40);
        void shade(Canvas canvas) => paintInnerShadow(
          canvas,
          RRect.fromRectAndRadius(box, Radius.zero),
          color: _ink,
          sigma: 0,
          offset: by,
          shape: shape,
          clip: true,
        );
        final exact = await _exact(shade);
        debugShapesAsNets = true;
        final canvas = TestRecordingCanvas();
        shade(canvas);
        expect(
          [for (final call in canvas.invocations) call.invocation.memberName],
          [#save, #translate, #drawVertices, #restore],
        );
        expect(_furthest(await _shot(shade), exact), lessThan(32));
      });
    }
  }

  for (final (name, border) in [
    ('inside', Border.all(color: _ink, width: 2)),
    (
      'in the middle',
      Border.all(color: _ink, strokeAlign: BorderSide.strokeAlignCenter),
    ),
    (
      'outside',
      Border.all(
        color: _ink,
        width: .5,
        strokeAlign: BorderSide.strokeAlignOutside,
      ),
    ),
  ]) {
    test('an even border $name is one line round equal corners', () async {
      void paint(Canvas canvas, BorderRadius corners) =>
          RawBoxDecoration(
            border: border,
            borderRadius: corners,
          ).createBoxPainter().paint(
            canvas,
            _rect.topLeft,
            ImageConfiguration(size: _rect.size),
          );
      List<Symbol> calls(BorderRadius corners) {
        final canvas = TestRecordingCanvas();
        paint(canvas, corners);
        return [
          for (final call in canvas.invocations) call.invocation.memberName,
        ];
      }

      const even = BorderRadius.all(Radius.circular(14));
      const top = BorderRadius.vertical(top: Radius.circular(14));
      expect(calls(even), [#drawDRRect]);
      final before = await _shot((canvas) => paint(canvas, even));
      debugShapesAsNets = true;
      expect(calls(even), [#drawRRect]);
      expect(calls(top), [#drawDRRect]);
      final (worst, _) = _apart(
        await _shot((canvas) => paint(canvas, even)),
        before,
      );
      expect(worst, lessThan(48));
    });
  }

  test('only an outline that a browser draws point by point is a net', () {
    final fill = Paint()..color = _ink;
    // Off the web it is the engine's own.
    expect(_calls(_shapes.values.first, fill), [#drawPath]);
    debugShapesAsNets = true;
    expect(
      _calls(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(9)),
        ),
        fill,
      ),
      [#drawRRect],
    );
    expect(_calls(const StarBorder(), fill), [#drawPath], reason: 'dents');
    expect(
      _calls(
        _shapes.values.first,
        Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      ),
      [#drawPath],
      reason: 'a blur',
    );
  });

  test('it is worked out once for a size', () {
    debugShapesAsNets = true;
    var asked = 0;
    final shape = _CountedShape(() => asked++);
    for (var i = 0; i < 5; i++) {
      paintShape(
        TestRecordingCanvas(),
        shape,
        _rect.shift(Offset(0, i * 3.7)),
        Paint()..color = _ink,
      );
    }
    expect(asked, 1);
  });
}

class _CountedShape extends BeveledRectangleBorder {
  const _CountedShape(this.onAsked)
    : super(borderRadius: const BorderRadius.all(Radius.circular(6)));

  final VoidCallback onAsked;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    onAsked();
    return super.getOuterPath(rect, textDirection: textDirection);
  }
}
