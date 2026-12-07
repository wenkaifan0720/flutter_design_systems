import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../book_marks.dart';
import '../../chrome_metrics.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// Which text colour a [LedgerSeal] is pressed in.
enum LedgerSealTone {
  /// Green, 7° off square: a goal met, a payment made.
  success,

  /// Vermilion, 6° the other way, its middle line larger: over budget.
  over,

  /// The secondary text colour, 5° off square, its middle line larger: a blank page.
  plain,
}

/// How large a [LedgerSeal] is pressed, on a phone and on the desktop.
enum LedgerSealSize {
  /// 112, 120 on the desktop: a section's verdict, an empty page's.
  regular(LedgerChromeMetrics.seal, 120),

  /// 104, 132 on the desktop: a receipt's, beside its figure.
  receipt(104, 132),

  /// 92: a memo slip's.
  memo(92, 92),

  /// 128, 150 on the desktop, its middle line larger: a sent transfer's
  /// stamp across its page.
  stamp(128, 150),

  /// 96, 112 on the desktop: the member's card on the profile.
  member(96, 112);

  const LedgerSealSize(this.phone, this.desk);

  /// Its round on a phone.
  final double phone;

  /// Its round from 1024.
  final double desk;
}

/// The seal: a milled-edge stamp pressed slightly off square, as the
/// source's `seal` draws it, 112 round: a fine ring, 96 milled ticks, two
/// rings inside (the inner one dotted), an overlay of its text colour fading to the
/// border, and three lines stamped in it: the [kicker] in tracked capitals,
/// the [value] in the italic serif (a line break allowed), the [foot] in
/// the mono. Pressed into the paper (multiplied), so the paper's grain
/// shows through. [size] presses it larger or smaller (its art scales, its
/// lines keep their type). [stamp] (the theme's [LedgerMarks.stamp] by
/// default) presses it in another outline, text colour, wear or turn. Read aloud as
/// its three lines.
///
/// ```dart
/// LedgerSeal(kicker: Text('Search'), value: Text('No\nentries'), foot: Text('October'), tone: LedgerSealTone.plain)
/// ```
class LedgerSeal extends StatelessWidget {
  /// A seal stamped [kicker], [value] and [foot].
  const LedgerSeal({
    required this.kicker,
    required this.value,
    required this.foot,
    this.tone = LedgerSealTone.success,
    this.size = LedgerSealSize.regular,
    this.stamp,
    this.style,
    super.key,
  });

  /// The top line, in tracked capitals.
  final Widget kicker;

  /// The middle line, in the italic serif; may break once.
  final Widget value;

  /// The bottom line, in the mono.
  final Widget foot;

  /// Its text colour.
  final LedgerSealTone tone;

  /// How large it is pressed.
  final LedgerSealSize size;

  /// The stamp it is pressed with; null takes the theme's
  /// ([LedgerMarks.stamp]: round, crisp, in the tone's colour and turn).
  final LedgerStamp? stamp;

  /// Its look, over `components.seal`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('kicker', kicker))
      ..add(ledgerSlotProperty('value', value))
      ..add(ledgerSlotProperty('foot', foot))
      ..add(EnumProperty<LedgerSealTone>('tone', tone))
      ..add(EnumProperty<LedgerSealSize>('size', size))
      ..add(
        DiagnosticsProperty<LedgerStamp>('stamp', stamp, defaultValue: null),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final (toneInk, toneTurn, wash) = switch (tone) {
      LedgerSealTone.success => (
        t.seal,
        LedgerChromeMetrics.sealTurn,
        _greenWash,
      ),
      LedgerSealTone.over => (
        t.sealOver,
        LedgerChromeMetrics.sealTurnOver,
        _greenWash,
      ),
      LedgerSealTone.plain => (
        t.sealColor,
        LedgerChromeMetrics.plainSealTurn,
        _inkWash,
      ),
    };
    final mark = stamp ?? t.marks.stamp;
    final so = LedgerStyleOf([style, t.components.seal], const {});
    final ink = so.foregroundColor ?? mark.color ?? toneInk;
    final turn = mark.tilt ?? toneTurn;
    // Pressed into the paper: each line laid over what is under it in the
    // paper's own press ([LedgerThemeData.pressBlend]). A copy, so the face
    // keeps its package: a style rebuilt from `fontFamily` alone, merged
    // onto the host's, took the package a second time
    // (`packages/ledger_ui/packages/ledger_ui/InterTight`) and fell back.
    TextStyle pressed(TextStyle s) {
      final over = so.textStyle;
      return (over == null ? s : s.merge(over.copyWith(color: null))).copyWith(
        foreground: Paint()
          ..color = ink
          ..blendMode = t.pressBlend,
      );
    }

    // The over and ink seals set their middle line larger, as the stamp
    // does (`.seal-big`); the desktop's green seal sets it 21 on 19.
    final wide = LedgerLayout.isWide(context);
    final pressedLarge = size == LedgerSealSize.stamp;
    final big = tone != LedgerSealTone.success || pressedLarge;
    final valueStyle = pressed(
      t.figureSmall
          .sized(big ? _valueBig : (wide ? _valueWide : _value))
          .line(switch (tone) {
            LedgerSealTone.success when pressedLarge => _valueLineInk,
            LedgerSealTone.success => wide ? _valueLineWide : _valueLine,
            LedgerSealTone.over => _valueLineOver,
            LedgerSealTone.plain => _valueLineInk,
          })
          .tracked(0)
          .italic,
    );
    final kickerStyle = pressed(
      t.label.sized(_kicker).line(_smallLine).tracked(_kickerTracking),
    );
    final footStyle = pressed(
      t.amount.sized(_foot).line(_smallLine).tracked(_footTracking),
    );
    return Semantics(
      label:
          '${ledgerTextOf(kicker) ?? ''}, ${(ledgerTextOf(value) ?? '').replaceAll('\n', ' ')}, ${ledgerTextOf(foot) ?? ''}',
      excludeSemantics: true,
      child: Transform.rotate(
        angle: turn * math.pi / 180,
        child: ConstrainedBox(
          // An oval and a box stand wider than tall.
          constraints: so.sized(
            BoxConstraints.tight(
              Size(
                (wide ? size.desk : size.phone) * mark.shape.aspect,
                wide ? size.desk : size.phone,
              ),
            ),
          ),
          child: CustomPaint(
            painter: mark.shape == LedgerStampShape.round && mark.wear == 0
                ? _SealPainter(ink, wash, t.pressBlend)
                : _StampPainter(ink, wash, t.pressBlend, mark.shape, mark.wear),
            // The lettering is cut into the engraving at its size, as a
            // monogram's is: the reader's text size would run it into the
            // rim. A screen reader reads it whole, and its page says it in
            // words too.
            child: MediaQuery.withNoTextScaling(
              child: Padding(
                padding:
                    so.padding(Directionality.of(context)) ?? EdgeInsets.zero,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ledgerText(
                      kicker,
                      upper: true,
                      textAlign: TextAlign.center,
                      style: kickerStyle,
                    ),
                    const SizedBox(height: _valueTop),
                    // The word keeps inside the dotted ring: a face wider
                    // than the book's serif (a mono) sets it smaller, never
                    // over the rim.
                    FractionallySizedBox(
                      widthFactor: _lettering,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ledgerText(
                          value,
                          textAlign: TextAlign.center,
                          style: valueStyle,
                        ),
                      ),
                    ),
                    const SizedBox(height: _valueFoot),
                    // Its foot is a figure or a date: left to right in any
                    // page ("+$36.40"), as a card face's printing is.
                    ledgerText(
                      foot,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: footStyle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // `.seal-k`: 600 7.5/10, .2em; `.seal-v`: italic 19/17, margin 4 0 3
  // (24/20 over, 24/21 ink); `.seal-s`: 500 8.5/10 mono, .04em.
  static const double _kicker = 7.5;
  static const double _kickerTracking = .2;
  static const double _smallLine = 10;
  static const double _value = 19;
  static const double _valueBig = 24;
  static const double _valueLine = 17;
  static const double _valueWide = 21;
  static const double _valueLineWide = 19;
  static const double _valueLineOver = 20;
  static const double _valueLineInk = 21;
  static const double _valueTop = 4;
  static const double _valueFoot = 3;
  static const double _foot = 8.5;
  static const double _footTracking = .04;

  // The wash: radial-gradient(circle, ink .12 0%, ink .05 72%, ink 0 73%)
  // (the ink seal's .08 and .03).
  static const (double, double) _greenWash = (.12, .05);
  static const (double, double) _inkWash = (.08, .03);

  // The dotted ring's span: 91 of the seal's 120.
  static const double _lettering = 91 / 120;
}

/// A stamp's engraving in another outline, or worn: the seal's rings and
/// milled ticks following the [shape] (on a grid 120 tall), its overlay inside
/// it, and its surface worn patchy by [wear] (a fixed scatter, so a stamp
/// wears the same each time it is drawn). Worn, the engraving is pressed as
/// one layer so the wear shows the paper.
class _StampPainter extends CustomPainter {
  _StampPainter(this.ink, this.wash, this.press, this.shape, this.wear);

  final Color ink;
  final (double, double) wash;
  final BlendMode press;
  final LedgerStampShape shape;
  final double wear;

  // The outline [inset] in from the edge of a [w] by 120 box.
  static Path _outline(LedgerStampShape shape, double w, double inset) {
    const h = 120.0;
    final l = inset, t = inset, r = w - inset, b = h - inset;
    switch (shape) {
      case LedgerStampShape.round:
        return Path()..addOval(Rect.fromLTRB(l, t, r, b));
      case LedgerStampShape.oval:
        return Path()..addOval(Rect.fromLTRB(l, t, r, b));
      case LedgerStampShape.box:
        final c = math.max(0.0, 12 - inset * .4);
        return Path()
          ..moveTo(l + c, t)
          ..lineTo(r - c, t)
          ..lineTo(r, t + c)
          ..lineTo(r, b - c)
          ..lineTo(r - c, b)
          ..lineTo(l + c, b)
          ..lineTo(l, b - c)
          ..lineTo(l, t + c)
          ..close();
      case LedgerStampShape.rosette:
        final path = Path();
        const steps = 360;
        final centre = Offset(w / 2, h / 2);
        for (var s = 0; s <= steps; s++) {
          final a = 2 * math.pi * s / steps;
          final radius = 60 - inset - 2.6 * (1 - math.cos(9 * a).abs());
          final p = centre + Offset(math.cos(a), math.sin(a)) * radius;
          s == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        return path..close();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.height / 120;
    final w = size.width / k;
    final box = Rect.fromLTWH(-2, -2, w + 4, 124);
    final worn = wear > 0;
    final blend = worn ? BlendMode.srcOver : press;
    canvas
      ..save()
      ..scale(k);
    if (worn) canvas.saveLayer(box, Paint()..blendMode = press);
    final centre = Offset(w / 2, 60);
    canvas
      ..save()
      ..clipPath(_outline(shape, w, 0))
      ..drawRect(
        box,
        Paint()
          ..blendMode = blend
          ..shader =
              RadialGradient(
                colors: [
                  ink.withValues(alpha: wash.$1),
                  ink.withValues(alpha: wash.$2),
                  ink.withValues(alpha: 0),
                ],
                stops: const [0, .72, .73],
              ).createShader(
                Rect.fromCircle(center: centre, radius: w / 2 * math.sqrt2),
              ),
      )
      ..restore();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink
      ..blendMode = blend;
    canvas.drawPath(_outline(shape, w, 1.5), line..strokeWidth = 1.3);
    // The milled ticks, 2.8 apart along the line half way through them.
    final ticks = Path();
    for (final metric in _outline(shape, w, 6.25).computeMetrics()) {
      final count = (metric.length / 3.52).round();
      for (var i = 0; i < count; i++) {
        final at = metric.getTangentForOffset(metric.length * i / count)!;
        final n = Offset(-at.vector.dy, at.vector.dx) * 2.25;
        ticks
          ..moveTo(at.position.dx - n.dx, at.position.dy - n.dy)
          ..lineTo(at.position.dx + n.dx, at.position.dy + n.dy);
      }
    }
    canvas
      ..drawPath(ticks, line..strokeWidth = .7)
      ..drawPath(_outline(shape, w, 11), line..strokeWidth = .9);
    // The dotted ring: dashes of 1 every 3.2.
    final dots = Path();
    for (final metric in _outline(shape, w, 14.5).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 3.2) {
        dots.addPath(
          metric.extractPath(d, math.min(d + 1, metric.length)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(dots, line..strokeWidth = .5);
    if (worn) {
      // Worn patches: a fixed scatter of soft holes in the ink.
      var seed = 7;
      double next() {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        return seed / 0x7fffffff;
      }

      final erase = Paint()..blendMode = BlendMode.dstOut;
      final holes = (260 * wear).round();
      for (var i = 0; i < holes; i++) {
        final at = Offset(next() * w, next() * 120);
        final radius = .6 + next() * 2.4 * (.5 + wear);
        erase.color = Color.fromRGBO(0, 0, 0, .35 + .6 * next());
        canvas.drawCircle(at, radius, erase);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.ink != ink ||
      old.wash != wash ||
      old.press != press ||
      old.shape != shape ||
      old.wear != wear;
}

/// The seal's engraving (`seal_art`, on its 120 grid) and its overlay.
class _SealPainter extends CustomPainter {
  _SealPainter(this.ink, this.wash, this.press);

  final Color ink;
  final (double, double) wash;
  final BlendMode press;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final centre = Offset(r, r);
    // CSS sizes a circle gradient to the farthest corner of its box.
    final reach = r * math.sqrt2;
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..blendMode = press
        ..shader = RadialGradient(
          colors: [
            ink.withValues(alpha: wash.$1),
            ink.withValues(alpha: wash.$2),
            ink.withValues(alpha: 0),
          ],
          stops: const [0, .72, .73],
        ).createShader(Rect.fromCircle(center: centre, radius: reach)),
    );
    canvas.save();
    canvas.scale(size.width / 120);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink
      ..blendMode = press;
    const c = Offset(60, 60);
    canvas.drawCircle(c, 58.5, line..strokeWidth = 1.3);
    final ticks = Path();
    for (var k = 0; k < 96; k++) {
      final a = 2 * math.pi * k / 96;
      final d = Offset(math.cos(a), math.sin(a));
      ticks
        ..moveTo(60 + 51.5 * d.dx, 60 + 51.5 * d.dy)
        ..lineTo(60 + 56 * d.dx, 60 + 56 * d.dy);
    }
    canvas.drawPath(ticks, line..strokeWidth = .7);
    canvas.drawCircle(c, 49, line..strokeWidth = .9);
    // The dotted ring: dashes of 1 every 3.2 round from its east point.
    const ring = 45.5;
    final dots = Path();
    final around = 2 * math.pi * ring;
    for (var d = 0.0; d < around; d += 3.2) {
      dots.addArc(
        Rect.fromCircle(center: c, radius: ring),
        d / ring,
        math.min(1, around - d) / ring,
      );
    }
    canvas.drawPath(dots, line..strokeWidth = .5);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.ink != ink || old.wash != wash || old.press != press;
}
