// Seven-segment figures for a readout behind an LCD or an LED display (StudioFigures.segments): each digit's seven
// bars, the unlit ones faintly showing, the lit ones in the display's ink and glow. Plumbing of StudioReadout.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

// The lit segments of each figure: a top, b top right, c bottom right, d bottom, e bottom left, f top left, g middle.
const Map<String, String> _segments = {
  '0': 'abcdef',
  '1': 'bc',
  '2': 'abged',
  '3': 'abgcd',
  '4': 'fgbc',
  '5': 'afgcd',
  '6': 'afgedc',
  '7': 'abc',
  '8': 'abcdefg',
  '9': 'abcdfg',
  '-': 'g',
  ' ': '',
};

/// Whether every character of [text] has a seven-segment form (digits, a minus, a colon, a point, a space).
bool studioHasSegments(String text) =>
    text.isNotEmpty &&
    text
        .split('')
        .every((ch) => _segments.containsKey(ch) || ch == ':' || ch == '.');

/// [text] as seven-segment figures [height] tall (the line's height), in [color], the unlit bars in [unlit], each lit
/// bar glowing at [glow] (0 none).
class StudioSegmentFigures extends StatelessWidget {
  /// [text] in segments.
  const StudioSegmentFigures({
    super.key,
    required this.text,
    required this.height,
    Color? color,
    @Deprecated('Use color. This was deprecated in studio_ui 4.1.0.')
    Color? ink,
    required this.unlit,
    this.glow = 1,
  }) : assert(color != null || ink != null, 'color is required'),
       color = (color ?? ink) as Color;

  /// The figures.
  final String text;

  /// The line's height.
  final double height;

  /// The lit bars' colour.
  final Color color;

  /// The same as [color].
  @Deprecated('Use color. This was deprecated in studio_ui 4.1.0.')
  Color get ink => color;

  /// The unlit bars' colour.
  final Color unlit;

  /// How strongly lit bars glow.
  final double glow;

  @override
  Widget build(BuildContext context) {
    final painter = _SegmentPainter(
      text: text,
      height: height,
      ink: color,
      unlit: unlit,
      glow: glow,
    );
    return Semantics(
      label: text,
      child: CustomPaint(size: painter.measure(), painter: painter),
    );
  }
}

class _SegmentPainter extends CustomPainter {
  _SegmentPainter({
    required this.text,
    required this.height,
    required this.ink,
    required this.unlit,
    required this.glow,
  });

  final String text;
  final double height;
  final Color ink;
  final Color unlit;
  final double glow;

  double get _digit => height * 0.74;
  double get _width => _digit * 0.52;
  double get _bar => math.max(1.5, _digit * 0.13);
  double get _gap => _digit * 0.2;

  double _advance(String ch) => switch (ch) {
    ':' => _bar * 2.4,
    '.' => _bar * 1.8,
    _ => _width + _gap,
  };

  Size measure() {
    var w = 0.0;
    for (final ch in text.split('')) {
      w += _advance(ch);
    }
    return Size(w, height);
  }

  // A bar from [a] to [b], pointed at both ends, a hair short of each so neighbours part.
  Path _barPath(Offset a, Offset b) {
    final d = b - a;
    final len = d.distance;
    final u = d / len;
    final n = Offset(-u.dy, u.dx) * (_bar / 2);
    final cut = _bar * 0.15;
    final p0 = a + u * cut;
    final p1 = b - u * cut;
    final tip = _bar / 2;
    return Path()
      ..moveTo(p0.dx, p0.dy)
      ..lineTo((p0 + u * tip + n).dx, (p0 + u * tip + n).dy)
      ..lineTo((p1 - u * tip + n).dx, (p1 - u * tip + n).dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo((p1 - u * tip - n).dx, (p1 - u * tip - n).dy)
      ..lineTo((p0 + u * tip - n).dx, (p0 + u * tip - n).dy)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final top = (height - _digit) / 2;
    final lit = Path();
    final off = Path();
    var x = 0.0;
    for (final ch in text.split('')) {
      if (ch == ':' || ch == '.') {
        final cx = x + _advance(ch) / 2 - _gap * 0.1;
        final r = _bar * 0.55;
        final ys = ch == ':'
            ? [top + _digit * 0.3, top + _digit * 0.72]
            : [top + _digit - r];
        for (final y in ys) {
          lit.addOval(Rect.fromCircle(center: Offset(cx, y), radius: r));
        }
        x += _advance(ch);
        continue;
      }
      // A slight lean, as a segment display's figures have.
      Offset at(double fx, double fy) =>
          Offset(x + fx * _width + (1 - fy) * _digit * 0.06, top + fy * _digit);
      final bars = {
        'a': (at(0, 0), at(1, 0)),
        'b': (at(1, 0), at(1, 0.5)),
        'c': (at(1, 0.5), at(1, 1)),
        'd': (at(0, 1), at(1, 1)),
        'e': (at(0, 0.5), at(0, 1)),
        'f': (at(0, 0), at(0, 0.5)),
        'g': (at(0, 0.5), at(1, 0.5)),
      };
      final on = _segments[ch] ?? '';
      for (final MapEntry(:key, :value) in bars.entries) {
        (on.contains(key) ? lit : off).addPath(
          _barPath(value.$1, value.$2),
          Offset.zero,
        );
      }
      x += _advance(ch);
    }
    if (unlit.a > 0) canvas.drawPath(off, Paint()..color = unlit);
    if (glow > 0) {
      canvas.drawPath(
        lit,
        Paint()
          ..color = ink.withValues(alpha: (0.5 * glow).clamp(0.0, 1.0))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * glow),
      );
    }
    canvas.drawPath(lit, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_SegmentPainter old) =>
      old.text != text ||
      old.height != height ||
      old.ink != ink ||
      old.unlit != unlit ||
      old.glow != glow;
}
