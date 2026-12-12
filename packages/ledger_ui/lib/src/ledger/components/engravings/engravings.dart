import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../book_marks.dart';
import '../../parts/engraving.dart';
import '../../theme.dart';

/// The guilloche rosette (`art.guilloche`), a banknote's turned ornament
/// on its 400 grid scaled to its box: eighteen waved rings (r 150 ± 24, ten
/// waves) at .45 and twelve inside (r 100 ± 9, sixteen waves) at .4, in
/// [color] (the green by default). Another [form] (the theme's
/// [LedgerPaper.guilloche]) engraves a medallion of waves or the lathe's
/// turned rings instead. Drawn behind a card's surface and as a page's watermark; it
/// says nothing to a screen reader.
///
/// ```dart
/// LedgerGuilloche(size: 320)
/// ```
class LedgerGuilloche extends StatelessWidget {
  /// A guilloche [size] across, in [color].
  const LedgerGuilloche({this.size = 400, this.color, this.form, super.key});

  /// Its width and height.
  final double size;

  /// Its text colour; null takes the green.
  final Color? color;

  /// Its form; null takes the theme's ([LedgerPaper.guilloche]: the
  /// rosette).
  final LedgerGuillocheForm? form;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        EnumProperty<LedgerGuillocheForm>('form', form, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final ink = color ?? t.accent;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: switch (form ?? t.marks.paper.guilloche) {
          LedgerGuillocheForm.rosette => _RosettePainter(ink),
          LedgerGuillocheForm.wave => _WavePainter(ink),
          LedgerGuillocheForm.lathe => _LathePainter(ink),
        },
      ),
    );
  }
}

/// Waves across the 400 grid, as a banknote's field: twenty-two interlaced
/// sine lines (six waves) whose swing swells to the middle and closes at
/// the edges, at .45, held in a medallion: cut to a ring 186 round and
/// framed by it and a second ring 6 past it, as the rosette and the
/// lathe stand round.
class _WavePainter extends CustomPainter {
  _WavePainter(this.color);

  final Color color;

  static final Path _waves = () {
    const lines = 22, waves = 6, steps = 240;
    final path = Path();
    for (var k = 0; k < lines; k++) {
      final y0 = 40 + 320 * k / (lines - 1);
      final ph = math.pi * k / 5;
      for (var s = 0; s <= steps; s++) {
        final x = 400 * s / steps;
        final swell = math.sin(math.pi * x / 400);
        final y =
            y0 + 14 * swell * math.sin(2 * math.pi * waves * x / 400 + ph);
        s == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
    }
    return path;
  }();

  static const Offset _centre = Offset(200, 200);
  static const double _ring = 186;
  static const double _outer = 192;

  @override
  void paint(Canvas canvas, Size size) {
    final rule = ledgerStroke(color, .45);
    canvas
      ..save()
      ..scale(size.width / 400, size.height / 400)
      ..save()
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: _centre, radius: _ring)),
      )
      ..drawPath(_waves, rule)
      ..restore()
      ..drawCircle(_centre, _ring, rule)
      ..drawCircle(_centre, _outer, rule)
      ..restore();
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}

/// The lathe's turned rings on the 400 grid: twenty-four rings from 40 to
/// 186 round, each rippled finely (forty-eight ripples, ± 1.6) as the tool
/// cuts it, at .4.
class _LathePainter extends CustomPainter {
  _LathePainter(this.color);

  final Color color;

  static final Path _rings = () {
    const rings = 24, steps = 384;
    final path = Path();
    for (var k = 0; k < rings; k++) {
      final r0 = 40 + 146 * k / (rings - 1);
      final ph = k.isEven ? 0.0 : math.pi / 48;
      for (var s = 0; s <= steps; s++) {
        final a = 2 * math.pi * s / steps;
        final r = r0 + 1.6 * math.sin(48 * a + ph);
        final x = 200 + r * math.cos(a), y = 200 + r * math.sin(a);
        s == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      path.close();
    }
    return path;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 400, size.height / 400)
      ..drawPath(_rings, ledgerStroke(color, .4))
      ..restore();
  }

  @override
  bool shouldRepaint(_LathePainter old) => old.color != color;
}

class _RosettePainter extends CustomPainter {
  _RosettePainter(this.color);

  final Color color;

  static final Path _outer = _rings(18, 360, 150, 24, 10);
  static final Path _inner = _rings(12, 320, 100, 9, 16);

  static Path _rings(int count, int steps, double r0, double amp, int waves) {
    final path = Path();
    for (var k = 0; k < count; k++) {
      final ph = 2 * math.pi * k / count;
      for (var s = 0; s <= steps; s++) {
        final t = 2 * math.pi * s / steps;
        final r = r0 + amp * math.sin(waves * t + ph);
        final x = 200 + r * math.cos(t), y = 200 + r * math.sin(t);
        s == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      path.close();
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 400, size.height / 400)
      ..drawPath(_outer, ledgerStroke(color, .45))
      ..drawPath(_inner, ledgerStroke(color, .4))
      ..restore();
  }

  @override
  bool shouldRepaint(_RosettePainter old) => old.color != color;
}

/// A banknote's border (`art.guilloche_band`): ten interlaced sine waves
/// (eighteen across) on a 600 by 14 strip stretched to its width, in
/// [color] at .45: the head of a receipt, a cheque and a form. Says
/// nothing to a screen reader.
///
/// ```dart
/// LedgerGuillocheBand()
/// ```
class LedgerGuillocheBand extends StatelessWidget {
  /// A band [height] tall, in [color].
  const LedgerGuillocheBand({this.height = 14, this.color, super.key});

  /// The band's height.
  final double height;

  /// Its text colour; null takes the green.
  final Color? color;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('height', height))
      ..add(ColorProperty('color', color, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BandPainter(color ?? context.ledgerTheme.accent),
      ),
    ),
  );
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.color);

  final Color color;

  static final Path _band = () {
    const w = 600.0, h = 14.0, waves = 18, lines = 10, amp = h * .32;
    final path = Path();
    for (var k = 0; k < lines; k++) {
      final ph = 2 * math.pi * k / lines;
      const steps = w ~/ 2;
      for (var s = 0; s <= steps; s++) {
        final x = w * s / steps;
        final y =
            h / 2 +
            amp *
                math.sin(2 * math.pi * waves * x / w + ph) *
                math.cos(math.pi * x / w + ph / 3);
        s == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
    }
    return path;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    // preserveAspectRatio="none": stretched, its strokes with it.
    canvas
      ..save()
      ..scale(size.width / 600, size.height / 14)
      ..drawPath(_band, ledgerStroke(color, .45))
      ..restore();
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.color != color;
}

/// A card's chip, engraved (`art.chip_art`) on its 40 by 30 grid fitted
/// in its box: the rounded plate, its contact lines and a hatched pad, in
/// [color].
///
/// ```dart
/// LedgerCardChip(width: 42, height: 32, color: Color(0xD1EFE9DD))
/// ```
class LedgerCardChip extends StatelessWidget {
  /// A chip [width] by [height], in [color].
  const LedgerCardChip({
    required this.width,
    required this.height,
    required this.color,
    super.key,
  });

  /// The chip's width.
  final double width;

  /// The chip's height.
  final double height;

  /// Its text colour.
  final Color color;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('height', height))
      ..add(ColorProperty('color', color));
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size(width, height), painter: _ChipPainter(color)),
  );
}

class _ChipPainter extends CustomPainter {
  _ChipPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // The SVG's default xMidYMid meet: scaled to fit, centred.
    final k = math.min(size.width / 40, size.height / 30);
    canvas
      ..save()
      ..translate((size.width - 40 * k) / 2, (size.height - 30 * k) / 2)
      ..scale(k)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(.6, .6, 38.8, 28.8),
          const Radius.circular(5),
        ),
        ledgerStroke(color, 1.1),
      )
      ..drawPath(
        Path()
          ..moveTo(.6, 10.5)
          ..lineTo(12, 10.5)
          ..moveTo(.6, 19.5)
          ..lineTo(12, 19.5)
          ..moveTo(28, 10.5)
          ..lineTo(39.4, 10.5)
          ..moveTo(28, 19.5)
          ..lineTo(39.4, 19.5)
          ..moveTo(12, .6)
          ..lineTo(12, 29.4)
          ..moveTo(28, .6)
          ..lineTo(28, 29.4)
          ..moveTo(12, 15)
          ..lineTo(28, 15),
        ledgerStroke(color, .8),
      )
      ..drawPath(
        ledgerHatchRect(13, 1.5, 27, 14, 2.2),
        ledgerStroke(ledgerWithOpacity(color, .7), .45),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ChipPainter old) => old.color != color;
}

/// A tear line of punched holes: a hole of the darker paper,
/// shaded by the rule's colour, 2.1
/// round (fading out by 2.6) every 9 along a strip 6 tall, whole holes
/// only, the spare length split between its ends (a hole cut at an end
/// reads as sliced by a slip's notch); [vertical] runs it down. Another
/// [edge] (the theme's [LedgerMarks.slipEdge]) tears, pinks, deckles or
/// rules the line instead, in the same strip. Says nothing.
///
/// ```dart
/// LedgerPerforation()
/// ```
class LedgerPerforation extends StatelessWidget {
  /// A tear line across, or down when [vertical].
  const LedgerPerforation({this.vertical = false, this.edge, super.key});

  /// Whether the line runs down rather than across.
  final bool vertical;

  /// How the slip parts there; null takes the theme's
  /// ([LedgerMarks.slipEdge]: punched holes).
  final LedgerSlipEdge? edge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'))
      ..add(EnumProperty<LedgerSlipEdge>('edge', edge, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final kind = edge ?? t.marks.slipEdge;
    return ExcludeSemantics(
      child: SizedBox(
        height: vertical ? null : 6,
        width: vertical ? 6 : null,
        child: CustomPaint(
          painter: kind == LedgerSlipEdge.perforated
              // Ledger's holes of the darker paper alone read as nothing on
              // the light paper (1.1:1, by day and by lamplight): each is
              // shaded by the rule's ink as well, so the tear line is seen.
              ? _PerfPainter(Color.alphaBlend(t.border, t.surfaceAlt), vertical)
              : _EdgePainter(kind, t.textFaint, vertical),
        ),
      ),
    );
  }
}

/// A tear line drawn as a line down the strip's middle: torn (an uneven
/// run of short tears), pinked (an even zigzag, 6 a tooth), deckled (a soft
/// wave) or straight (a rule), a hair thick.
class _EdgePainter extends CustomPainter {
  _EdgePainter(this.edge, this.color, this.vertical);

  final LedgerSlipEdge edge;
  final Color color;
  final bool vertical;

  // The torn line's swings, a fixed run so a slip tears the same each
  // time it is drawn.
  static const List<double> _tears = [
    .2,
    -.9,
    .5,
    -.3,
    1,
    -.6,
    .1,
    -1,
    .7,
    -.2,
    .4,
    -.8,
    .9,
    -.5,
    .3,
    -.7,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final run = vertical ? size.height : size.width;
    if (run <= 0) return;
    canvas.save();
    if (vertical) {
      // Drawn across, turned down the strip.
      canvas
        ..translate(size.width, 0)
        ..rotate(math.pi / 2);
    }
    const mid = 3.0;
    final path = Path()..moveTo(0, mid);
    switch (edge) {
      case LedgerSlipEdge.torn:
        for (var x = 0.0, i = 0; x < run; i++) {
          x = math.min(run, x + 3 + 2 * (i % 3));
          path.lineTo(x, mid + 2.2 * _tears[i % _tears.length]);
        }
      case LedgerSlipEdge.pinked:
        for (var x = 0.0, up = true; x < run; up = !up) {
          x = math.min(run, x + 3);
          path.lineTo(x, up ? mid - 2.4 : mid + 2.4);
        }
      case LedgerSlipEdge.deckle:
        for (var x = 0.0; x <= run; x += 1) {
          path.lineTo(x, mid + 1.4 * math.sin(x / 5) + .6 * math.sin(x / 1.7));
        }
      case LedgerSlipEdge.straight:
      case LedgerSlipEdge.perforated:
        path.lineTo(run, mid);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..strokeJoin = StrokeJoin.miter
          ..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.edge != edge || old.color != color || old.vertical != vertical;
}

class _PerfPainter extends CustomPainter {
  _PerfPainter(this.color, this.vertical);

  final Color color;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final run = vertical ? size.height : size.width;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    // As many whole holes (each 6 across) as the run holds, 9 apart, the
    // spare split between the two ends.
    final holes = run < _hole ? 0 : ((run - _hole) / _pitch).floor() + 1;
    final lead = (run - (holes - 1) * _pitch - _hole) / 2;
    for (var i = 0; i < holes; i++) {
      final at = lead + i * _pitch;
      final c = vertical ? Offset(3, at + 3) : Offset(at + 3, 3);
      canvas.drawCircle(
        c,
        2.6,
        Paint()
          ..shader = ui.Gradient.radial(
            c,
            2.6,
            [color, color, color.withValues(alpha: 0)],
            const [0, 2.1 / 2.6, 1],
          ),
      );
    }
    canvas.restore();
  }

  static const double _hole = 6;
  static const double _pitch = 9;

  @override
  bool shouldRepaint(_PerfPainter old) =>
      old.color != color || old.vertical != vertical;
}

/// A page's watermark: the guilloche rosette in the green
/// at .36, fading out down its lower half (a phone's, 360 round), or at.
/// 42 fading out from its middle (the desktop's, 300 round), placed as
/// Ledger places it over the page's column (top −10, right −150 on a
/// phone; top 156, left 476 from 1024). Stand it as a screen's backdrop
/// (`LedgerScreen(backdrop: const LedgerWatermark())`); it says nothing.
///
/// ```dart
/// LedgerWatermark()
/// ```
class LedgerWatermark extends StatelessWidget {
  /// A page's watermark.
  const LedgerWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // A paper without its watermark ([LedgerPaper.watermark]) shows none.
    if (!t.marks.paper.watermark) return const SizedBox.shrink();
    final wide = LedgerLayout.isWide(context);
    final size = wide ? _deskSize : _phoneSize;
    final art = IgnorePointer(
      child: ExcludeSemantics(
        child: Opacity(
          opacity: wide ? _deskOpacity : _phoneOpacity,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (box) => wide
                // radial-gradient(closest-side, #000 62%, transparent).
                ? ui.Gradient.radial(
                    box.center,
                    box.shortestSide / 2,
                    [
                      const Color(0xFF000000),
                      const Color(0xFF000000),
                      const Color(0x00000000),
                    ],
                    const [0, .62, 1],
                  )
                // linear-gradient(180deg, #000 0 38%, transparent 92%).
                : ui.Gradient.linear(
                    box.topCenter,
                    box.bottomCenter,
                    [
                      const Color(0xFF000000),
                      const Color(0xFF000000),
                      const Color(0x00000000),
                    ],
                    const [0, .38, .92],
                  ),
            child: LedgerGuilloche(size: size, color: t.accent),
          ),
        ),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        wide
            ? PositionedDirectional(
                top: _deskTop,
                start: _deskStart,
                child: art,
              )
            : PositionedDirectional(top: _phoneTop, end: _phoneEnd, child: art),
      ],
    );
  }

  static const double _phoneSize = 360;
  static const double _deskSize = 300;
  static const double _phoneOpacity = .36;
  static const double _deskOpacity = .42;
  static const double _phoneTop = -10;
  static const double _phoneEnd = -150;
  static const double _deskTop = 156;
  static const double _deskStart = 476;
}
