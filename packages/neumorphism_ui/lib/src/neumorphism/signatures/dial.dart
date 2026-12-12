// The dials, cast from the wall: a fluted setting dial, the same dial counting a span of time, the small gauge, the knob. Each is an
// object, so each keeps its circle; no sentence ever stands on one. A dome holds a figure and two short lines at most.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawChartBounds, RawDialPicker, RawGauge;

import '../helpers/icon_slot.dart';

import '../controls.dart';
import '../localizations.dart';
import '../frames.dart';
import '../helpers/geometry.dart';
import '../helpers/reach.dart' show NeumorphicSurfacePlace;
import '../chrome_metrics.dart';
import '../helpers/part_layout.dart';
import '../theme.dart';
import '../component_themes.dart';
import '../styled.dart';
import '../helpers/moulded.dart';
import '../helpers/pointer_depth.dart' show neumorphicPaintHoverSwell;
import '../helpers/relief.dart' show NeumorphicReliefDepth, neumorphicElevation;

double _ang(double v, double lo, double hi) =>
    -135 + 270 * ((v - lo) / (hi - lo)).clamp(0.0, 1.0);

/// One tick of a dial's scale, in the 400 unit box.
typedef _Tick = ({double deg, int rank, bool on});

/// How far an instrument surface's scale numerals grow with the text: they stand between ticks, and at twice the size they
/// ran into them. Its readout grows in full (see [_instrument]).
const double _faceTextScale = 1.3;

/// An instrument surface: [build] runs with the text scale held at [_faceTextScale] for the scale's numerals, and is handed
/// the reader's own scaler for the readout and supporting text.
Widget _instrument(
  BuildContext context,
  Widget Function(BuildContext context, TextScaler reader) build,
) {
  final reader = MediaQuery.textScalerOf(context);
  return MediaQuery.withClampedTextScaling(
    maxScaleFactor: _faceTextScale,
    child: Builder(builder: (context) => build(context, reader)),
  );
}

/// [child] at the reader's own text scale, inside an instrument surface.
Widget _atReader(BuildContext context, TextScaler reader, Widget child) =>
    MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: reader),
      child: child,
    );

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.c,
    required this.flat,
    required this.large,
    required this.ticks,
    required this.arcTo,
    required this.gradFrom,
    required this.gradTo,
    this.notch,
    required this.bead,
    required this.beadR,
  });
  final NeumorphicColors c;
  final bool flat, large;
  final List<_Tick> ticks;
  final double arcTo;
  final Offset gradFrom, gradTo;
  final double? notch;
  final double bead, beadR;

  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 400;
    final mid = s.center(Offset.zero);
    Rect ring(double f) =>
        Rect.fromCircle(center: mid, radius: s.width * f / 2);
    final body = ring(1),
        moat = ring(.75),
        collar = ring(.61),
        dome = ring(.52);
    double u(double small, double big) => large ? big : small;

    neumorphicPaintRaised(
      canvas,
      Path()..addOval(body),
      c,
      light: (Offset(-u(14, 24), -u(14, 24)), u(30, 54)),
      dark: (Offset(u(16, 28), u(16, 28)), u(36, 64)),
      darkColor: c.shadowDeep,
      flat: flat,
    );
    if (flat) {
      canvas.drawOval(body.deflate(.5), neumorphicStrokePaint(c.quiet, 1));
    }
    neumorphicPaintPressed(
      canvas,
      Path()..addOval(moat),
      c,
      light: (Offset(-u(8, 12), -u(8, 12)), u(16, 26)),
      dark: (Offset(u(9, 14), u(9, 14)), u(18, 28)),
      flat: flat,
    );
    if (flat) canvas.drawOval(moat, neumorphicStrokePaint(c.quiet, 1));

    Offset at(double r, double deg) =>
        neumorphicDialPoint(mid.dx, mid.dy, r * k, deg);
    for (final t in ticks) {
      // The scale gives way round where it is now: a tick beside the long one (the set point's lit tick half a
      // degree on) read as a doubled stroke, //. The set point still shows in the arc's bead and the readout.
      if (notch != null && (t.deg - notch!).abs() < 5) continue;
      final (r0, r1) = switch (t.rank) {
        2 => (176.0, 194.0),
        1 => (181.0, 192.0),
        _ => (184.0, 191.0),
      };
      final color = t.on
          ? c.pigment
          : t.rank == 2
          ? c.text
          : c.quiet;
      canvas.drawLine(
        at(r0, t.deg),
        at(r1, t.deg),
        neumorphicStrokePaint(
          color,
          (t.on || t.rank == 2 ? 2.6 : 1.6) * k.clamp(.8, 1.2),
        ),
      );
    }

    final from = -135.0;
    final arc = neumorphicDialArc(mid.dx, mid.dy, 136 * k, from, arcTo);
    if (arcTo > from) {
      if (!flat) {
        canvas.drawPath(
          arc,
          neumorphicStrokePaint(c.pigment.withValues(alpha: .10), 30 * k),
        );
      }
      canvas.drawPath(
        arc,
        neumorphicStrokePaint(c.pigment, 14 * k)
          ..shader = _gradient(
            gradFrom.scale(k, k) + (mid - Offset(s.width / 2, s.width / 2)),
            gradTo.scale(k, k) + (mid - Offset(s.width / 2, s.width / 2)),
          ),
      );
    }
    // Where it is now: the scale's one long tick, reaching in from the scale toward the arc. A solid ink wedge there
    // read as a stray cursor, an ink body of its own (law 5), fighting the knob and the lit ticks.
    if (notch != null) {
      canvas.drawLine(
        at(162, notch!),
        at(196, notch!),
        neumorphicStrokePaint(c.text, 3 * k.clamp(.8, 1.2)),
      );
    }

    neumorphicPaintRaised(
      canvas,
      Path()..addOval(collar),
      c,
      light: (Offset(-u(7, 11), -u(7, 11)), u(16, 24)),
      dark: (Offset(u(9, 14), u(9, 14)), u(20, 32)),
      darkColor: c.shadowDeep,
      flat: flat,
    );
    if (flat) canvas.drawOval(collar, neumorphicStrokePaint(c.quiet, 1));
    // Each flute's shade stands past its lit stroke, away from the light: clockwise under a light at the top left.
    final past = c.lit(const Offset(1.7, 0)).dx;
    for (var i = 0; i < 80; i++) {
      final a = i * 4.5;
      final w = 1.5 * k.clamp(.75, 1.2);
      canvas.drawLine(
        at(109, a),
        at(119, a),
        neumorphicStrokePaint(c.fluteHighlight, w),
      );
      canvas.drawLine(
        at(109, a + past),
        at(119, a + past),
        neumorphicStrokePaint(c.fluteShadow, w),
      );
    }

    neumorphicPaintRaised(
      canvas,
      Path()..addOval(dome),
      c,
      light: (Offset(-u(4, 6), -u(4, 6)), u(10, 14)),
      lightColor: c.highlightSoft,
      dark: (Offset(u(7, 11), u(7, 11)), u(16, 24)),
      surface: neumorphicRadialGradient(
        dome,
        c.litAcross(.34),
        .28,
        [c.domeLight, c.domeMid, c.domeDark],
        const [0, .46, 1],
      ),
      flat: flat,
    );
    if (flat) canvas.drawOval(dome, neumorphicStrokePaint(c.quiet, 1));

    if (arcTo > from || bead >= from) {
      final b = at(136, bead);
      final box = Rect.fromCircle(center: b, radius: beadR);
      neumorphicPaintRaised(
        canvas,
        Path()..addOval(box),
        c,
        light: (const Offset(-2, -2), 4),
        lightColor: c.highlightSoft,
        dark: (const Offset(3, 3), 7),
        darkColor: c.shadowDeep,
        surface: neumorphicLinearGradient(box, c.litAngle(145), [
          c.domeLight,
          c.domeMid,
        ]),
        flat: flat,
      );
      if (flat) canvas.drawOval(box, neumorphicStrokePaint(c.quiet, 1));
      canvas.drawCircle(b, beadR / 3, neumorphicFillPaint(c.pigment));
    }
  }

  Shader _gradient(Offset a, Offset b) => LinearGradient(
    colors: [c.pigmentHi, c.pigment],
  ).createShader(Rect.fromPoints(a, b), textDirection: TextDirection.ltr);

  @override
  bool shouldRepaint(_DialPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.large != large ||
      o.arcTo != arcTo ||
      o.notch != notch ||
      o.bead != bead ||
      o.beadR != beadR ||
      o.gradFrom != gradFrom ||
      o.gradTo != gradTo ||
      o.ticks.length != ticks.length ||
      !_sameTicks(o.ticks, ticks);
  bool _sameTicks(List<_Tick> a, List<_Tick> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// A figure with a degree sign stands optically centred: the sign hangs out to the right by [hang], so the figure's
/// digits, not the digits and the sign, sit on the centre.
Widget _hung(String figure, TextStyle style, double hang) {
  final text = Text(figure, textAlign: TextAlign.center, style: style);
  return figure.endsWith('°') && hang != 0
      ? Transform.translate(offset: Offset(hang, 0), child: text)
      : text;
}

bool _dialWordsFit(
  BuildContext context,
  double width,
  double height,
  List<(String?, TextStyle)> words, {
  double extraWidth = 0,
  TextScaler? scaler,
}) {
  var usedHeight = 4.0;
  for (final (word, style) in words) {
    if (word == null) continue;
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler ?? MediaQuery.textScalerOf(context),
    )..layout();
    final fits = painter.width + extraWidth <= width;
    usedHeight += painter.height;
    painter.dispose();
    if (!fits) return false;
  }
  return usedHeight <= height;
}

Widget _dialReadout({
  required BuildContext context,
  String? figure,
  required TextStyle figureStyle,
  String? label,
  Widget? icon,
  required TextStyle labelStyle,
  String? sub,
  required TextStyle subStyle,
  double hang = 0,
}) {
  return Directionality(
    textDirection: Directionality.of(context),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text.rich(
            TextSpan(
              children: [
                if (icon != null)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: neumorphicIconSlot(
                        icon,
                        size: labelStyle.fontSize,
                        color: labelStyle.color,
                      ),
                    ),
                  ),
                TextSpan(text: label),
              ],
            ),
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
          const SizedBox(height: 2),
        ],
        if (figure != null) _hung(figure, figureStyle, hang),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(sub, textAlign: TextAlign.center, style: subStyle),
        ],
      ],
    ),
  );
}

/// The hero of a page you set something on: a fluted dial on the wall, 340 on a phone, 530 on a desktop, not in a card. The pigment arc runs
/// to the [value] you've set, a long text colour tick marks [now], the ticks between them are lit: what's still to come. Two round keys stand in the
/// corners a circle leaves. [compact]: on a phone a small dial beside its text, about 130 tall, for a page where this isn't the job.
/// At larger text sizes the setting has priority in the centre. Longer supporting
/// text moves below the dial. A value wider than the surface appears above it.
///
/// ```dart
/// NeumorphicDial(value: 21.5, min: 10, max: 30, now: 21, label: 'Rising to', labelIcon: Icon(NeumorphicGlyphs.flame), figure: '21.5°', sub: 'Now 21.0°', onDecrease: () {}, onIncrease: () {})
/// ```
class NeumorphicDial extends StatelessWidget {
  /// Creates a [NeumorphicDial].
  const NeumorphicDial({
    super.key,
    this.style,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.now,
    this.step,
    this.major,
    this.label,
    this.labelIcon,
    required this.figure,
    this.sub,
    this.caption,
    this.captionDetail,
    this.onDecrease,
    this.onIncrease,
    this.compact = false,
  });

  /// What's set, on [min]..[max].
  final double value, min, max;

  /// Where it is now: the scale's long tick. None if it has no reading.
  final double? now;

  /// A tick every [step]; a heavy, labelled tick every [major]. By default forty ticks and four spans.
  final double? step, major;

  /// One or two words over the figure, and its glyph. They go to the pigment: this is what's running.
  final String? label;

  /// The glyph displayed beside the dial label.
  final Widget? labelIcon;

  /// The big figure in the dome.
  final String figure;

  /// A short line under it.
  final String? sub;

  /// A line under the dial: what this will do, and when.
  final String? caption, captionDetail;

  /// Called when the decrease key is activated; null disables that key.
  final VoidCallback? onDecrease;

  /// Called when the increase key is activated; null disables that key.
  final VoidCallback? onIncrease;

  /// Whether to use the compact arrangement.
  final bool compact;

  List<_Tick> _ticks(double lo, double hi, double st, double mj, double? n) {
    final count = ((hi - lo) / st + 1e-6).floor();
    final out = <_Tick>[];
    for (var i = 0; i <= count; i++) {
      final v = lo + i * st;
      final isMajor = ((v - lo) / mj - ((v - lo) / mj).round()).abs() < 1e-6;
      final isMid =
          !isMajor &&
          ((v - lo) / (st * 2) - ((v - lo) / (st * 2)).round()).abs() < 1e-6;
      final on =
          n != null && v >= math.min(n, value) && v <= math.max(n, value);
      out.add((
        deg: _ang(v, lo, hi),
        rank: isMajor ? 2 : (isMid ? 1 : 0),
        on: on,
      ));
    }
    return out;
  }

  /// The part's own style, over the theme's [NeumorphicThemeData.dialStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  // A picture with things placed on it (its keys at its foot): one item for ui_core's keyline check, at its box.
  // An instrument's face: its scale's numerals grow with the text only so far (at twice the size they ran into their
  // ticks). The setting takes priority in the centre when space is tight.
  Widget build(BuildContext context) => _instrument(context, _build);

  Widget _build(BuildContext context, TextScaler reader) {
    final t = NeumorphicTheme.of(context);
    final lo = min;
    final hi = max > min ? max : min + 1;
    final mj = major ?? _roundSpan(hi - lo);
    final st = step ?? mj / 8;
    final v = value.clamp(lo, hi).toDouble();
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));

    if (compact && !t.desk) {
      // The band's words at the reader's own size, as every part's are; only the small dial's figure keeps the face's
      // limit (otherwise inside the instrument the words would stay at 1.3 while the page round them doubles).
      return _atReader(
        context,
        reader,
        NeumorphicHeroBand(
          style: style,
          object: MediaQuery.withClampedTextScaling(
            maxScaleFactor: _faceTextScale,
            child: NeumorphicMiniDial(
              value: v,
              min: lo,
              max: hi,
              now: now,
              figure: figure,
              live: true,
              size: 112,
              style: style,
            ),
          ),
          // The small dial carries the figure; its words name it and don't print it again ('4' in the dial and '4'
          // beside it). With a caption of its own, the name stands over the caption.
          overline: caption == null ? null : label,
          title: caption ?? label ?? figure,
          body: sub,
          // The pair's faces span its slot: less's on the start (the words' keyline when the pair wraps under them),
          // more's on the end (the row's end keyline beside them), ten apart as ever.
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeumorphicSurfacePlace(
                alignment: AlignmentDirectional.centerStart,
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.remove),
                  iconSize: look.iconSize,
                  semanticLabel: NeumorphicLocalizations.of(context).less,
                  onPressed: onDecrease,
                ),
              ),
              SizedBox(width: _pairGap(context)),
              NeumorphicSurfacePlace(
                alignment: AlignmentDirectional.centerEnd,
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.add),
                  iconSize: look.iconSize,
                  semanticLabel: NeumorphicLocalizations.of(context).more,
                  onPressed: onIncrease,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final large = t.desk;
    return LayoutBuilder(
      builder: (context, box) => _whole(
        context,
        t,
        math.min(
          neumorphicSizeOf(
            look,
            Size.square(large ? 530.0 : 340.0),
          ).shortestSide,
          box.maxWidth,
        ),
        box.maxWidth,
        lo,
        hi,
        st,
        mj,
        v,
        reader,
      ),
    );
  }

  Widget _whole(
    BuildContext context,
    NeumorphicThemeData t,
    double size,
    double column,
    double lo,
    double hi,
    double st,
    double mj,
    double v,
    TextScaler reader,
  ) {
    final c = t.colors;
    final large = t.desk;
    final flat = NeumorphicFlatScope.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final labelStyle = (large ? t.textTheme.body : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w700, color: c.pigmentText)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final subStyle = (large ? t.textTheme.body : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w600, color: c.textTertiary)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final big =
        (large
                ? t.textTheme.text(
                    112,
                    104,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  )
                : t.textTheme.text(
                    64,
                    64,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  ))
            .copyWith(color: look.foregroundColor);
    final numbers = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w700, color: c.textSecondary)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);

    final iconWidth = labelIcon == null ? 0.0 : (labelStyle.fontSize ?? 14) + 4;
    bool fits(double width, double height, TextStyle digits) => _dialWordsFit(
      context,
      width,
      height,
      [(label, labelStyle), (figure, digits), (sub, subStyle)],
      extraWidth: iconWidth,
      scaler: reader,
    );
    final roomy = fits(size * .46, size * .46, big);
    final width = size * (roomy ? .46 : .58);
    final height = size * (roomy ? .46 : .50);
    final digits = roomy
        ? big
        : t.textTheme.text(
            large ? 70 : 40,
            large ? 70 : 40,
            weight: FontWeight.w200,
            tracking: -.04,
          );
    final allInside = roomy || fits(width, height, digits);
    final figureInside =
        allInside ||
        _dialWordsFit(context, width, height, [
          (figure, digits),
        ], scaler: reader);
    Widget readout({required bool showFigure, required bool showWords}) =>
        _atReader(
          context,
          reader,
          _dialReadout(
            context: context,
            figure: showFigure ? figure : null,
            figureStyle: figureInside ? digits : big,
            label: showWords ? label : null,
            icon: labelIcon,
            labelStyle: labelStyle,
            sub: showWords ? sub : null,
            subStyle: subStyle,
            hang: roomy ? (large ? 10 : 6) : 0,
          ),
        );

    final labels = <Widget>[];
    final tickHeight = math.max(
      20.0,
      MediaQuery.textScalerOf(context).scale(20),
    );
    final tickWidth = math.max(
      60.0,
      MediaQuery.textScalerOf(context).scale(60),
    );
    final spans = ((hi - lo) / mj + 1e-6).floor();
    for (var i = 0; i <= spans; i++) {
      final val = lo + i * mj;
      final word = NeumorphicLocalizations.of(context).formatNumber(val);
      final measure = TextPainter(
        text: TextSpan(text: word, style: numbers),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      // Keep the complete label rectangle inside the circular face. The usual
      // tick radius is unchanged; small faces bring enlarged words inward.
      final halfDiagonal =
          math.sqrt(
            measure.width * measure.width + measure.height * measure.height,
          ) /
          2;
      final labelRadius = math.min(
        160 * size / 400,
        math.max(0.0, size / 2 - halfDiagonal - 1),
      );
      measure.dispose();
      final p = neumorphicDialPoint(
        size / 2,
        size / 2,
        labelRadius,
        _ang(val, lo, hi),
      );
      labels.add(
        Positioned(
          left: p.dx - tickWidth / 2,
          top: p.dy - tickHeight / 2,
          width: tickWidth,
          height: tickHeight,
          child: Center(child: Text(word, maxLines: 1, style: numbers)),
        ),
      );
    }

    final dial = Directionality(
      textDirection: TextDirection.ltr,
      child: neumorphicOwnSize(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  c: c,
                  flat: flat,
                  large: large,
                  ticks: _ticks(lo, hi, st, mj, now),
                  arcTo: _ang(v, lo, hi),
                  gradFrom: const Offset(60, 330),
                  gradTo: const Offset(250, 60),
                  notch: now == null ? null : _ang(now!, lo, hi),
                  bead: _ang(v, lo, hi),
                  beadR: 12,
                ),
              ),
            ),
            ...labels,
            if (figureInside)
              Positioned.fill(
                child: Center(
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Center(
                      child: readout(showFigure: true, showWords: allInside),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final keySize = large ? 72.0 : 52.0;
    final keyIcon = large ? 28.0 : 20.0;
    // The keys belong to the dial: in a very wide column they stay beside it, not out at the column's edges. Where the
    // column is narrow they would sit on the plate's rim; they drop under its foot until a key's own radius of ground
    // shows between them and the plate.
    final stageWidth = math.min(column, size + 2 * keySize);
    final k = keySize / 2;
    final across = stageWidth / 2 - k;
    final reach = size / 2 + 2 * k;
    final drop = math.max(
      0.0,
      math.sqrt(math.max(0.0, reach * reach - across * across)) -
          (size / 2 - k),
    );
    final stage = Center(
      heightFactor: 1,
      child: SizedBox(
        width: stageWidth,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: drop),
              child: Center(heightFactor: 1, child: dial),
            ),
            // The keys stand by the scale's ends, less by its low end and more by its high: the scale turns clockwise
            // in any reading direction (a dial is not mirrored), so they do not swap in right to left.
            Positioned(
              left: 0,
              bottom: 0,
              child: NeumorphicSurfacePlace(
                alignment: _left(context),
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.remove),
                  size: keySize,
                  iconSize: look.iconSize ?? keyIcon,
                  semanticLabel: NeumorphicLocalizations.of(context).less,
                  onPressed: onDecrease,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: NeumorphicSurfacePlace(
                alignment: _right(context),
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.add),
                  size: keySize,
                  iconSize: look.iconSize ?? keyIcon,
                  semanticLabel: NeumorphicLocalizations.of(context).more,
                  onPressed: onIncrease,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final whole = NeumorphicColumn(
      gap: large ? 28 : 24,
      children: [
        if (!figureInside) readout(showFigure: true, showWords: true),
        stage,
        if (figureInside && !allInside && (label != null || sub != null))
          readout(showFigure: false, showWords: true),
        if (caption != null) _Say(say: caption!, note: captionDetail),
      ],
    );
    final room = look.padding(Directionality.of(context));
    return room == null ? whole : Padding(padding: room, child: whole);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(DoubleProperty('major', major, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('labelIcon', labelIcon, defaultValue: null),
      )
      ..add(StringProperty('figure', figure))
      ..add(StringProperty('sub', sub, defaultValue: null))
      ..add(StringProperty('caption', caption, defaultValue: null))
      ..add(StringProperty('captionDetail', captionDetail, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDecrease', onDecrease))
      ..add(ObjectFlagProperty<VoidCallback>.has('onIncrease', onIncrease))
      ..add(DiagnosticsProperty<bool>('compact', compact, defaultValue: false));
  }
}

/// A scale for a dial that wasn't given one: the smallest 1, 2 or 5 times a power of ten that makes at most six spans, so 40 to 90 reads 40, 50, 60 and never 52.5.
double _roundSpan(double range) {
  final want = range / 6;
  final unit = math.pow(10, (math.log(want) / math.ln10).floor()).toDouble();
  for (final k in const [1.0, 2.0, 5.0]) {
    if (k * unit >= want - 1e-9) return k * unit;
  }
  return 10 * unit;
}

class _Say extends StatelessWidget {
  const _Say({required this.say, this.note, this.noteMark});
  final String say;
  final String? note;
  final Widget? noteMark;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          say,
          textAlign: TextAlign.center,
          style: t.textTheme.value.tabular,
        ),
        const SizedBox(height: 2),
        if (note != null)
          noteMark == null
              ? Text(
                  note!,
                  textAlign: TextAlign.center,
                  style: t.textTheme.caption.tabular,
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    noteMark!,
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        note!,
                        textAlign: TextAlign.center,
                        style: t.textTheme.caption.tabular,
                      ),
                    ),
                  ],
                ),
      ],
    );
  }
}

/// The same dial counting a span of time: what's on now. 240 on a phone, 300 on a desktop. A tick a minute; the arc to where you are; the
/// minutes still to come lit in the pigment. The span's two ends stand in the corners a circle leaves. [compact]: on a phone a small
/// dial beside its text, about 130 tall, so the page's own job shows on the first screen.
///
/// ```dart
/// NeumorphicSpanDial(start: '12:30', end: '13:15', elapsed: 35, total: 45, tag: '13:05', figure: '10', unit: 'min left', title: 'A thing that is on now', note: 'A place')
/// ```
class NeumorphicSpanDial extends StatelessWidget {
  /// Creates a [NeumorphicSpanDial].
  const NeumorphicSpanDial({
    super.key,
    this.style,
    required this.start,
    required this.end,
    required this.elapsed,
    required this.total,
    this.tag,
    required this.figure,
    this.unit,
    this.title,
    this.note,
    this.noteMark,
    this.compact = false,
  });

  /// The formatted start of the time span.
  final String start;

  /// The formatted end of the time span.
  final String end;

  /// How far along, of [total]: minutes, or any unit.
  final double elapsed, total;

  /// A short line over the figure, in the pigment: the time now.
  final String? tag;

  /// The formatted value to display.
  final String figure;

  /// Under the figure: 'min left'.
  final String? unit;

  /// What the span is, under the dial.
  final String? title, note;

  /// A shape mark before [note].
  final Widget? noteMark;

  /// Whether to use the compact arrangement.
  final bool compact;

  /// The part's own style, over the theme's [NeumorphicThemeData.dialStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => _instrument(context, _build);

  Widget _build(BuildContext context, TextScaler reader) {
    final t = NeumorphicTheme.of(context);
    final whole = total > 0 ? total : 1.0;
    final gone = elapsed.clamp(0, whole).toDouble();
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    if (compact && !t.desk) {
      // The band's words at the reader's own size, as every part's are; only the small dial's figure keeps the face's
      // limit (otherwise inside the instrument the words would stay at 1.3 while the page round them doubles).
      return _atReader(
        context,
        reader,
        NeumorphicHeroBand(
          style: style,
          object: MediaQuery.withClampedTextScaling(
            maxScaleFactor: _faceTextScale,
            child: NeumorphicMiniDial(
              value: gone,
              min: 0,
              max: whole,
              figure: figure,
              live: true,
              size: 112,
              style: style,
            ),
          ),
          overline: tag,
          title: title ?? figure,
          body: unit == null ? note : '$figure $unit, $start to $end',
        ),
      );
    }
    final large = t.desk;
    return LayoutBuilder(
      builder: (context, box) => _whole(
        context,
        t,
        math.min(
          neumorphicSizeOf(
            look,
            Size.square(large ? 300.0 : 240.0),
          ).shortestSide,
          box.maxWidth,
        ),
        whole,
        gone,
        reader,
      ),
    );
  }

  Widget _whole(
    BuildContext context,
    NeumorphicThemeData t,
    double size,
    double whole,
    double gone,
    TextScaler reader,
  ) {
    final c = t.colors;
    final large = t.desk;
    final flat = NeumorphicFlatScope.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final n = whole <= 120 ? whole.round() : 60;
    final each = whole / n;
    final ticks = <_Tick>[
      for (var m = 0; m <= n; m++)
        (
          deg: -135 + 270 * m / n,
          rank: (m % 15 == 0) ? 2 : (m % 5 == 0 ? 1 : 0),
          on: m * each >= gone,
        ),
    ];
    final tagStyle = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w700, color: c.pigmentText)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final subStyle = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w600, color: c.textTertiary)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final big =
        (large
                ? t.textTheme.text(
                    64,
                    62,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  )
                : t.textTheme.text(
                    48,
                    48,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  ))
            .copyWith(color: look.foregroundColor);
    final ends = t.textTheme.micro
        .copyWith(fontWeight: FontWeight.w700, color: c.textSecondary)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final inline = _dialWordsFit(context, size * .46, size * .46, [
      (tag, tagStyle),
      (figure, big),
      (unit, subStyle),
    ], scaler: reader);
    final readout = _atReader(
      context,
      reader,
      _dialReadout(
        context: context,
        figure: figure,
        figureStyle: big,
        label: tag,
        labelStyle: tagStyle,
        sub: unit,
        subStyle: subStyle,
      ),
    );
    final deg = -135 + 270 * gone / whole;
    final dial = Directionality(
      textDirection: TextDirection.ltr,
      child: neumorphicOwnSize(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  c: c,
                  flat: flat,
                  large: false,
                  ticks: ticks,
                  arcTo: deg,
                  gradFrom: const Offset(60, 330),
                  gradTo: const Offset(330, 160),
                  bead: deg,
                  beadR: 9,
                ),
              ),
            ),
            if (inline)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(size * .27),
                  child: Center(child: readout),
                ),
              ),
          ],
        ),
      ),
    );
    final stage = Center(
      heightFactor: 1,
      child: SizedBox(
        width: size,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              dial,
              Positioned(
                left: 0,
                bottom: 0,
                child: Text(start, maxLines: 1, style: ends),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Text(end, maxLines: 1, style: ends),
              ),
            ],
          ),
        ),
      ),
    );
    final column = NeumorphicColumn(
      gap: large ? 20 : 18,
      children: [
        stage,
        if (!inline) readout,
        if (title != null) _Say(say: title!, note: note, noteMark: noteMark),
      ],
    );
    final room = look.padding(Directionality.of(context));
    return room == null ? column : Padding(padding: room, child: column);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('start', start))
      ..add(StringProperty('end', end))
      ..add(DoubleProperty('elapsed', elapsed))
      ..add(DoubleProperty('total', total))
      ..add(StringProperty('tag', tag, defaultValue: null))
      ..add(StringProperty('figure', figure))
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(StringProperty('note', note, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('compact', compact, defaultValue: false));
  }
}

class _MiniPainter extends CustomPainter {
  _MiniPainter(this.c, this.flat, this.to, this.tick, this.live);
  final NeumorphicColors c;
  final bool flat, live;
  final double to;
  final double? tick;
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 120;
    final mid = s.center(Offset.zero);
    neumorphicPaintPressed(
      canvas,
      Path()..addOval(Offset.zero & s),
      c,
      light: (const Offset(-5, -5), 11),
      dark: (const Offset(5, 5), 11),
      flat: flat,
    );
    if (flat) {
      canvas.drawOval(Offset.zero & s, neumorphicStrokePaint(c.quiet, 1));
    }
    canvas.drawPath(
      neumorphicDialArc(mid.dx, mid.dy, 49 * k, -135, to),
      neumorphicStrokePaint(live ? c.pigment : c.textSecondary, 8 * k),
    );
    if (tick != null) {
      canvas.drawLine(
        neumorphicDialPoint(mid.dx, mid.dy, 41.5 * k, tick!),
        neumorphicDialPoint(mid.dx, mid.dy, 56.5 * k, tick!),
        neumorphicStrokePaint(c.text, 2.6 * k),
      );
    }
    final dome = Rect.fromCircle(center: mid, radius: s.width * .31);
    neumorphicPaintRaised(
      canvas,
      Path()..addOval(dome),
      c,
      light: (const Offset(-3, -3), 7),
      lightColor: c.highlightSoft,
      dark: (const Offset(4, 4), 10),
      surface: neumorphicRadialGradient(
        dome,
        c.litAcross(.34),
        .28,
        [c.domeLight, c.domeMid, c.domeDark],
        const [0, .5, 1],
      ),
      flat: flat,
    );
    if (flat) canvas.drawOval(dome, neumorphicStrokePaint(c.quiet, 1));
  }

  @override
  bool shouldRepaint(_MiniPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.to != to ||
      o.tick != tick ||
      o.live != live;
}

/// The small dial, by itself: a moat, an arc in it to what's set, a text colour tick at the reading, a dome with the figure. 104 by default. [live]: the arc
/// is in the pigment, for the one that's running. Off, it's colour.
///
/// ```dart
/// NeumorphicMiniDial(value: 21.5, min: 10, max: 30, now: 21, figure: '21.0°', live: true)
/// ```
class NeumorphicMiniDial extends StatelessWidget {
  /// Creates a [NeumorphicMiniDial].
  const NeumorphicMiniDial({
    super.key,
    this.style,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.now,
    required this.figure,
    this.live = false,
    this.size = 104,
  }) : assert(min < max),
       assert(size > 0);

  /// The current value on the dial scale.
  final double value;

  /// The lower bound of the dial scale.
  final double min;

  /// The upper bound of the dial scale.
  final double max;

  /// An optional reference marker on the dial scale.
  final double? now;

  /// The formatted value to display.
  final String figure;

  /// Whether to emphasize the active state with the pigment colour.
  final bool live;

  /// The diameter of the dial face in logical pixels.
  final double size;

  /// The part's own style, over the theme's [NeumorphicThemeData.dialStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => _instrument(context, _build);

  Widget _build(BuildContext context, TextScaler reader) {
    final t = NeumorphicTheme.of(context);
    final hi = max > min ? max : min + 1;
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final digits = t.textTheme
        .text(20, 24, weight: FontWeight.w600, tracking: -.01)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(
          neumorphicSizeOf(look, Size.square(size)).shortestSide,
          constraints.biggest.shortestSide,
        );
        final inline = _dialWordsFit(context, diameter * .58, diameter * .58, [
          (figure, digits),
        ], scaler: reader);
        // The dial keeps its size at every text size: a figure wider than it
        // takes the width it needs under it, and only one wider than the room
        // scales down to it.
        return Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: diameter,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: CustomPaint(
                          painter: _MiniPainter(
                            t.colors,
                            NeumorphicFlatScope.of(context),
                            _ang(value, min, hi),
                            now == null ? null : _ang(now!, min, hi),
                            live,
                          ),
                        ),
                      ),
                      if (inline)
                        Padding(
                          padding:
                              look.padding(Directionality.of(context)) ??
                              EdgeInsets.all(diameter * .21),
                          child: Center(
                            child: _atReader(
                              context,
                              reader,
                              _hung(figure, digits, 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!inline) ...[
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _atReader(
                        context,
                        reader,
                        _hung(figure, digits, 0),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(StringProperty('figure', figure))
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(DoubleProperty('size', size, defaultValue: 104));
  }
}

/// One reading of a few, on the wall: the small dial, a name and a state under it. Set three in a `NeumorphicGridOf` straight into the wall, no slab.
///
/// ```dart
/// NeumorphicGauge(value: 21.5, min: 10, max: 30, now: 21, figure: '21.0°', name: 'A zone', note: 'Rising to 21.5°', noteIcon: Icon(NeumorphicGlyphs.flame), live: true)
/// ```
class NeumorphicGauge extends StatelessWidget {
  /// Creates a [NeumorphicGauge].
  const NeumorphicGauge({
    super.key,
    this.style,
    this.focusNode,
    this.autofocus = false,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.now,
    required this.figure,
    required this.name,
    this.note,
    this.noteIcon,
    this.live = false,
    this.onPressed,
  }) : assert(min < max);

  /// The current value on the gauge scale.
  final double value;

  /// The lower bound of the gauge scale.
  final double min;

  /// The upper bound of the gauge scale.
  final double max;

  /// An optional reference marker on the gauge scale.
  final double? now;

  /// The formatted value to display.
  final String figure;

  /// The name displayed for this item.
  final String name;

  /// Supporting text displayed with the primary content.
  final String? note;

  /// The glyph displayed beside the supporting note.
  final Widget? noteIcon;

  /// Whether to emphasize the active state with the pigment colour.
  final bool live;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  /// The part's own style, over the theme's [NeumorphicThemeData.dialStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  // Its name and note stand under its small dial and grow with the text in full; the dial holds its own face.
  Widget build(BuildContext context) => _build(context);

  Widget _build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final noteStyle = t.textTheme.micro
        .copyWith(color: live ? c.pigmentText : c.textTertiary)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    // Its own width where it is given room (a row, a wrap), so its face and ring hug the dial; a grid cell's tight
    // width still centres it.
    final tile = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          widthFactor: 1,
          heightFactor: 1,
          child: NeumorphicMiniDial(
            value: value,
            min: min,
            max: max,
            now: now,
            figure: figure,
            live: live,
            size: t.desk ? 120 : 104,
            style: style,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          style: t.textTheme
              .text(14, 18, weight: FontWeight.w700)
              .merge(look.textStyle)
              .copyWith(color: look.foregroundColor),
        ),
        if (note != null) ...[
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                if (noteIcon != null)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: neumorphicIconSlot(
                        noteIcon,
                        size: look.iconSize ?? 14,
                        color: noteStyle.color,
                      ),
                    ),
                  ),
                TextSpan(text: note),
              ],
            ),
            textAlign: TextAlign.center,
            style: noteStyle,
          ),
        ],
      ],
    );
    // ui_core's gauge: one node for a screen reader, the name and the figure
    // with its note, the scale held between [min] and [max].
    final reading = RawGauge(
      value: value,
      min: min,
      max: max,
      semanticLabel: name,
      semanticValue: note == null ? figure : '$figure, $note',
      builder: (context, gauge) => RawChartBounds(child: tile),
    );
    final room = look.padding(Directionality.of(context));
    final Widget held = room == null
        ? reading
        : Padding(padding: room, child: reading);
    return onPressed == null
        ? held
        : NeumorphicTap(
            focusNode: focusNode,
            autofocus: autofocus,
            onPressed: onPressed,
            semanticLabel: name,
            child: held,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(StringProperty('figure', figure))
      ..add(StringProperty('name', name))
      ..add(StringProperty('note', note, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('noteIcon', noteIcon, defaultValue: null),
      )
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.c, this.flat, this.value);
  final NeumorphicColors c;
  final bool flat;
  final double value;
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 120;
    final mid = s.center(Offset.zero);
    for (var i = 0; i < 11; i++) {
      final a = -135.0 + 27 * i;
      final on = i / 10 <= value + 1e-9;
      canvas.drawLine(
        neumorphicDialPoint(mid.dx, mid.dy, 52 * k, a),
        neumorphicDialPoint(mid.dx, mid.dy, 57 * k, a),
        neumorphicStrokePaint(on ? c.pigment : c.quiet, 2),
      );
    }
    final cap = Rect.fromCircle(center: mid, radius: s.width * .34);
    neumorphicPaintRaised(
      canvas,
      Path()..addOval(cap),
      c,
      light: (const Offset(-3, -3), 7),
      dark: (const Offset(4, 4), 9),
      surface: neumorphicRadialGradient(
        cap,
        c.litAcross(.34),
        .28,
        [c.domeLight, c.domeMid, c.domeDark],
        const [0, .5, 1],
      ),
      flat: flat,
    );
    if (flat) canvas.drawOval(cap, neumorphicStrokePaint(c.quiet, 1));
    final a = -135 + 270 * value;
    // The pointer stands on the cap, 4 in from its rim: at .3 of the width it straddled the rim, half on the cap.
    final at = neumorphicDialPoint(mid.dx, mid.dy, cap.width / 2 - 3.5 - 4, a);
    canvas.drawCircle(at, 3.5, neumorphicFillPaint(c.pigment));
  }

  @override
  bool shouldRepaint(_KnobPainter o) =>
      o.c != c || o.flat != flat || o.value != value;
}

/// A round knob, 76: a level you turn, on a scale of ticks that light as it goes.
///
/// Without [onChanged] it shows a level. With it, it turns: a press or a drag
/// points it at the pointer, the arrows step it (Page Up and Page Down a
/// tenth, Home and End the ends), and a screen reader hears a slider. Focus
/// lifts its cap, as a slider's thumb rises.
///
/// ```dart
/// NeumorphicKnob(value: .38)
/// ```
///
/// ```dart
/// NeumorphicKnob(
///   value: volume,
///   semanticLabel: 'Volume',
///   onChanged: (next) => setState(() => volume = next),
/// )
/// ```
class NeumorphicKnob extends StatelessWidget {
  /// Creates a [NeumorphicKnob].
  const NeumorphicKnob({
    super.key,
    this.style,
    required this.value,
    this.onChanged,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatter,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  }) : assert(value >= 0 && value <= 1),
       assert(divisions == null || divisions > 0);

  /// 0 to 1.
  final double value;

  /// Called as it turns; null shows the level only.
  final ValueChanged<double>? onChanged;

  /// Its stops; null turns it in hundredths.
  final int? divisions;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How a screen reader says a value; null: a percentage.
  final String Function(double value)? semanticFormatter;

  /// Called as a drag or a key starts turning it.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends, or after a key turned it.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The part's own style, over the theme's [NeumorphicThemeData.dialStyle].
  ///
  /// Reads only `minimumSize`, `maximumSize` and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final knob = neumorphicSizeOf(look, const Size.square(76));
    Widget face(double shown, Set<WidgetState> states) => SizedBox.fromSize(
      size: knob,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: CustomPaint(
          painter: _KnobPainter(
            c,
            NeumorphicFlatScope.of(context),
            shown.clamp(0, 1).toDouble(),
          ),
          foregroundPainter:
              states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.hovered)
              ? _KnobLift(
                  c,
                  neumorphicElevation(t, look),
                  pointer: !states.contains(WidgetState.focused),
                )
              : null,
        ),
      ),
    );
    // Off, it is still heard as a slider at its value, without its steps.
    // The knob keeps its own size: a stretching parent places it at its
    // start rather than spreading the dial's hit area.
    final divisions = this.divisions;
    return neumorphicOwnSize(
      width: knob.width,
      height: knob.height,
      child: RawDialPicker(
        value: value,
        onChanged: onChanged,
        // A stepped knob stops on its divisions; a free one on hundredths.
        step: divisions == null ? .01 : 1 / divisions,
        max: 1,
        pageStep: divisions == null ? .1 : null,
        // It turns clockwise either way round, as the ticks light.
        matchTextDirection: false,
        tickCount: 10,
        format: (v, _) => semanticFormatter?.call(v) ?? '${(v * 100).round()}%',
        semanticLabel: semanticLabel,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, dial) => face(dial.value, dial.states),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double)>.has(
          'semanticFormatter',
          semanticFormatter,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The knob's cap rising: lifted for the keyboard's focus, a little swell under
// the pointer, as a slider's thumb.
class _KnobLift extends CustomPainter {
  _KnobLift(this.c, this.elevation, {required this.pointer});
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final bool pointer;

  @override
  void paint(Canvas canvas, Size s) {
    final cap = Path()
      ..addOval(
        Rect.fromCircle(center: s.center(Offset.zero), radius: s.width * .34),
      );
    if (pointer) {
      neumorphicPaintHoverSwell(
        canvas,
        cap,
        c,
        reach: .6,
        elevation: elevation,
      );
    } else {
      neumorphicPaintFocusLift(canvas, cap, c, reach: .6, elevation: elevation);
    }
  }

  @override
  bool shouldRepaint(_KnobLift o) =>
      o.c != c || o.elevation != elevation || o.pointer != pointer;
}

/// A knob with its name and its figure beside it.
///
/// ```dart
/// NeumorphicKnobRow(value: .38, label: 'Level', figure: '38%')
/// ```
class NeumorphicKnobRow extends StatelessWidget {
  /// Creates a [NeumorphicKnobRow].
  const NeumorphicKnobRow({
    super.key,
    this.style,
    required this.value,
    required this.label,
    required this.figure,
  }) : assert(value >= 0 && value <= 1);

  /// The normalized knob setting, from zero to one.
  final double value;

  /// The text identifying this item or control.
  final String label;

  /// The formatted value to display.
  final String figure;

  /// The part's own style, over the theme's [NeumorphicThemeData.dialStyle].
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    return NeumorphicFitRow(
      fill: 1,
      gap: NeumorphicTheme.of(context).desk ? 12 : 10,
      shrink: true,
      children: [
        NeumorphicKnob(value: value, style: style),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: t.textTheme.micro
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            Text(
              figure,
              style: t.textTheme.value.tabular
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('label', label))
      ..add(StringProperty('figure', figure));
  }
}

/// A signature's compact form: the object beside its text, straight into the wall, about 130 tall on a phone. The stars draw one with `compact: true`.
///
/// ```dart
/// NeumorphicHeroBand(object: NeumorphicMiniDial(value: 40, figure: '40'), overline: 'Now', title: 'A title', body: 'A line about it')
/// ```
class NeumorphicHeroBand extends StatelessWidget {
  /// Creates a [NeumorphicHeroBand].
  const NeumorphicHeroBand({
    super.key,
    this.style,
    required this.object,
    required this.title,
    this.overline,
    this.body,
    this.trailing,
  });

  /// The featured dial, illustration or other supplied widget.
  final Widget object;

  /// The primary heading.
  final String title;

  /// Short text displayed above the main heading.
  final String? overline;

  /// Supporting text below the title.
  final String? body;

  /// Optional content after the text block.
  final Widget? trailing;

  /// The part's own style, over the theme's [NeumorphicThemeData.heroStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.heroStyle,
    ], NeumorphicStatesScope.of(context));
    final band = ConstrainedBox(
      constraints: neumorphicSizeConstraints(
        look,
        const BoxConstraints(minHeight: 120),
      ),
      child: NeumorphicBeside(
        object: object,
        gap: 18,
        minTextWidth: 130,
        maxObject: .5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overline != null)
              Text(
                overline!,
                style: t.textTheme.micro
                    .copyWith(
                      fontWeight: FontWeight.w700,
                      color: t.colors.pigmentText,
                    )
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
            Text(
              title,
              style: t.textTheme.value
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            if (body != null)
              Text(
                body!,
                style: t.textTheme.caption.tabular
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
            if (trailing != null) ...[const SizedBox(height: 10), trailing!],
          ],
        ),
      ),
    );
    final room = look.padding(Directionality.of(context));
    return room == null ? band : Padding(padding: room, child: band);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('title', title))
      ..add(StringProperty('overline', overline, defaultValue: null))
      ..add(StringProperty('body', body, defaultValue: null));
  }
}

/// The space between a pair of round keys laid out in their boxes, the first's surface at its start and the second's
/// at its end, so the surfaces stand ten apart: both boxes' space between the surfaces makes up the rest. A round key's box is
/// its surface, never under the minimum touch target and as tall as the medium line ([NeumorphicChromeMetrics.lineOf]).
double _pairGap(BuildContext context) {
  final face = NeumorphicTheme.of(context).density.height(44);
  final box = math.max(
    math.max(NeumorphicChromeMetrics.targetOf(context).width, face),
    NeumorphicChromeMetrics.lineOf(context),
  );
  return math.max(0, 10 - 2 * (box - face));
}

/// A surface on the left, or on the right, whichever way the text reads: a dial is not mirrored.
AlignmentDirectional _left(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? AlignmentDirectional.centerEnd
    : AlignmentDirectional.centerStart;
AlignmentDirectional _right(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? AlignmentDirectional.centerStart
    : AlignmentDirectional.centerEnd;
