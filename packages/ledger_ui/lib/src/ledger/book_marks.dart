import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How a leader runs between a name and its value.
enum LedgerLeaderStyle {
  /// Dots, the bank book's (Ledger's own).
  dots,

  /// Short dashes.
  dashes,

  /// One unbroken rule.
  rule,

  /// Nothing: the name and the value stand apart on the line.
  none,
}

/// The leader between a name and its value ([LedgerThemeData.marks]):
/// dots every 5 (Ledger's own), dashes, a rule or none, [pitch] apart and
/// [weight] thick (a dot's width).
///
/// ```dart
/// LedgerLeader(style: LedgerLeaderStyle.dashes, pitch: 6)
/// ```
@immutable
class LedgerLeader with Diagnosticable {
  /// A leader of [style], [pitch] apart and [weight] thick.
  const LedgerLeader({
    this.style = LedgerLeaderStyle.dots,
    this.pitch = 5,
    this.weight = 1.7,
  });

  /// Ledger's own: dots 1.7 across every 5.
  static const LedgerLeader dots = LedgerLeader();

  /// Dashes of 3 every 6, a hair thick.
  static const LedgerLeader dashes = LedgerLeader(
    style: LedgerLeaderStyle.dashes,
    pitch: 6,
    weight: 1,
  );

  /// One rule a hair thick.
  static const LedgerLeader rule = LedgerLeader(
    style: LedgerLeaderStyle.rule,
    weight: 1,
  );

  /// No leader.
  static const LedgerLeader none = LedgerLeader(style: LedgerLeaderStyle.none);

  /// What it draws.
  final LedgerLeaderStyle style;

  /// From one dot or dash to the next.
  final double pitch;

  /// A dot's width, or the dash's and the rule's thickness.
  final double weight;

  /// Paints the leader in [color] along [size], on its middle line.
  void paint(Canvas canvas, Size size, Color color) {
    if (style == LedgerLeaderStyle.none || size.width <= 0) return;
    final mid = size.height / 2;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    switch (style) {
      case LedgerLeaderStyle.dots:
        // A dot solid to its radius and faded out .3 past it, as Chrome
        // draws Ledger's radial-gradient dots.
        final r = weight / 2;
        final fade = r + .3;
        final clear = color.withValues(alpha: 0);
        final step = math.max(pitch, weight);
        for (var x = math.max(mid, fade); x - fade < size.width; x += step) {
          final centre = Offset(x, mid);
          canvas.drawCircle(
            centre,
            fade,
            Paint()
              ..shader = RadialGradient(
                colors: [color, color, clear],
                stops: [0, r / fade, 1],
              ).createShader(Rect.fromCircle(center: centre, radius: fade)),
          );
        }
      case LedgerLeaderStyle.dashes:
        final paint = Paint()..color = color;
        final step = math.max(pitch, 2 * weight);
        final dash = step / 2;
        for (var x = 0.0; x < size.width; x += step) {
          canvas.drawRect(
            Rect.fromLTWH(
              x,
              mid - weight / 2,
              math.min(dash, size.width - x),
              weight,
            ),
            paint,
          );
        }
      case LedgerLeaderStyle.rule:
        canvas.drawRect(
          Rect.fromLTWH(0, mid - weight / 2, size.width, weight),
          Paint()..color = color,
        );
      case LedgerLeaderStyle.none:
        break;
    }
    canvas.restore();
  }

  /// This leader with the given values replaced.
  LedgerLeader copyWith({
    LedgerLeaderStyle? style,
    double? pitch,
    double? weight,
  }) => LedgerLeader(
    style: style ?? this.style,
    pitch: pitch ?? this.pitch,
    weight: weight ?? this.weight,
  );

  /// Between [a] and [b]: the numbers move, the style turns at the middle.
  static LedgerLeader lerp(LedgerLeader a, LedgerLeader b, double t) =>
      identical(a, b)
      ? a
      : LedgerLeader(
          style: t < .5 ? a.style : b.style,
          pitch: lerpDouble(a.pitch, b.pitch, t)!,
          weight: lerpDouble(a.weight, b.weight, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is LedgerLeader &&
      other.style == style &&
      other.pitch == pitch &&
      other.weight == weight;

  @override
  int get hashCode => Object.hash(style, pitch, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerLeaderStyle>('style', style))
      ..add(DoubleProperty('pitch', pitch))
      ..add(DoubleProperty('weight', weight));
  }
}

/// The rule over a statement's total.
enum LedgerTotalRule {
  /// Two rules, the book's (Ledger's own).
  double,

  /// One rule.
  single,

  /// None: the total stands on its leader alone.
  none,
}

/// The book's rules ([LedgerThemeData.marks]): the rule over a total
/// ([totals]), the accountant's double underline under a total's figure
/// ([underlineTotals]) and the red margin rule down a page's start
/// ([margin]).
///
/// ```dart
/// LedgerRules(underlineTotals: true, margin: true)
/// ```
@immutable
class LedgerRules with Diagnosticable {
  /// The book's rules.
  const LedgerRules({
    this.totals = LedgerTotalRule.double,
    this.underlineTotals = false,
    this.margin = false,
  });

  /// The rule over a total.
  final LedgerTotalRule totals;

  /// Whether a total's figure is underlined twice, as an accountant closes a
  /// column.
  final bool underlineTotals;

  /// Whether a page carries the red double margin rule down its start.
  final bool margin;

  /// These rules with the given values replaced.
  LedgerRules copyWith({
    LedgerTotalRule? totals,
    bool? underlineTotals,
    bool? margin,
  }) => LedgerRules(
    totals: totals ?? this.totals,
    underlineTotals: underlineTotals ?? this.underlineTotals,
    margin: margin ?? this.margin,
  );

  /// Between [a] and [b]: each turns at the middle.
  static LedgerRules lerp(LedgerRules a, LedgerRules b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is LedgerRules &&
      other.totals == totals &&
      other.underlineTotals == underlineTotals &&
      other.margin == margin;

  @override
  int get hashCode => Object.hash(totals, underlineTotals, margin);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerTotalRule>('totals', totals))
      ..add(
        FlagProperty(
          'underlineTotals',
          value: underlineTotals,
          ifTrue: 'totals underlined',
        ),
      )
      ..add(FlagProperty('margin', value: margin, ifTrue: 'margin rule'));
  }
}

/// The paper's grain under a page.
enum LedgerPaperGrain {
  /// Plain paper (Ledger's own).
  plain,

  /// Laid paper: close lines across, chain lines down.
  laid,

  /// Feint ruled: a faint line every 24.
  feint,

  /// Squared: a faint grid every 16.
  quadrille,
}

/// The engraving the paper carries (a watermark, a plate, a card).
enum LedgerGuillocheForm {
  /// The rosette (Ledger's own).
  rosette,

  /// Waves across, as a banknote's border.
  wave,

  /// The lathe's turned rings.
  lathe,
}

/// The paper ([LedgerThemeData.marks]): its [grain] under a page, the
/// guilloche it is engraved with and whether a page carries its
/// [watermark].
///
/// ```dart
/// LedgerPaper(grain: LedgerPaperGrain.laid, guilloche: LedgerGuillocheForm.wave)
/// ```
@immutable
class LedgerPaper with Diagnosticable {
  /// The paper.
  const LedgerPaper({
    this.grain = LedgerPaperGrain.plain,
    this.guilloche = LedgerGuillocheForm.rosette,
    this.watermark = true,
  });

  /// The grain under a page.
  final LedgerPaperGrain grain;

  /// The guilloche's form, wherever it is engraved.
  final LedgerGuillocheForm guilloche;

  /// Whether a [LedgerWatermark] draws.
  final bool watermark;

  /// This paper with the given values replaced.
  LedgerPaper copyWith({
    LedgerPaperGrain? grain,
    LedgerGuillocheForm? guilloche,
    bool? watermark,
  }) => LedgerPaper(
    grain: grain ?? this.grain,
    guilloche: guilloche ?? this.guilloche,
    watermark: watermark ?? this.watermark,
  );

  /// Between [a] and [b]: each turns at the middle.
  static LedgerPaper lerp(LedgerPaper a, LedgerPaper b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is LedgerPaper &&
      other.grain == grain &&
      other.guilloche == guilloche &&
      other.watermark == watermark;

  @override
  int get hashCode => Object.hash(grain, guilloche, watermark);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerPaperGrain>('grain', grain))
      ..add(EnumProperty<LedgerGuillocheForm>('guilloche', guilloche))
      ..add(
        FlagProperty('watermark', value: watermark, ifFalse: 'no watermark'),
      );
  }
}

/// A stamp's outline, and how much wider than tall it stands ([aspect]).
enum LedgerStampShape {
  /// Round (Ledger's own).
  round(1),

  /// Oval, wider than tall.
  oval(1.32),

  /// A box with clipped corners.
  box(1.4),

  /// A rosette's scalloped edge.
  rosette(1);

  const LedgerStampShape(this.aspect);

  /// Its width over its height: a seal of this outline stands this many
  /// times as wide as it is tall.
  final double aspect;
}

/// The stamp a seal is pressed with ([LedgerThemeData.marks]): its
/// [shape], its [color] (null: the seal's tone), its [wear] from crisp (0) to
/// patchy (1) and its [tilt] in degrees (null: the seal's own turn).
///
/// ```dart
/// LedgerStamp(shape: LedgerStampShape.oval, wear: .4, tilt: 0)
/// ```
@immutable
class LedgerStamp with Diagnosticable {
  /// A stamp.
  const LedgerStamp({
    this.shape = LedgerStampShape.round,
    Color? color,
    @Deprecated('Use color. This was deprecated in ledger_ui 4.1.0.')
    Color? ink,
    this.wear = 0,
    this.tilt,
  }) : color = color ?? ink;

  /// Its outline.
  final LedgerStampShape shape;

  /// Its text colour; null takes the seal's tone (green, red or the text colour).
  final Color? color;

  /// Its colour; null takes the seal's tone (green, red or the text colour).
  @Deprecated('Use color. This was deprecated in ledger_ui 4.1.0.')
  Color? get ink => color;

  /// How worn its surface is: 0 crisp, 1 patchy.
  final double wear;

  /// Its turn in degrees; null takes the seal's own.
  final double? tilt;

  /// This stamp with the given values replaced.
  LedgerStamp copyWith({
    LedgerStampShape? shape,
    Color? color,
    @Deprecated('Use color. This was deprecated in ledger_ui 4.1.0.')
    Color? ink,
    double? wear,
    double? tilt,
  }) => LedgerStamp(
    shape: shape ?? this.shape,
    color: color ?? ink ?? this.color,
    wear: wear ?? this.wear,
    tilt: tilt ?? this.tilt,
  );

  /// Between [a] and [b]: the text colour, the wear and the tilt move, the shape
  /// turns at the middle.
  static LedgerStamp lerp(LedgerStamp a, LedgerStamp b, double t) =>
      identical(a, b)
      ? a
      : LedgerStamp(
          shape: t < .5 ? a.shape : b.shape,
          color: Color.lerp(a.color, b.color, t),
          wear: lerpDouble(a.wear, b.wear, t)!,
          tilt: a.tilt == null || b.tilt == null
              ? (t < .5 ? a.tilt : b.tilt)
              : lerpDouble(a.tilt, b.tilt, t),
        );

  @override
  bool operator ==(Object other) =>
      other is LedgerStamp &&
      other.shape == shape &&
      other.color == color &&
      other.wear == wear &&
      other.tilt == tilt;

  @override
  int get hashCode => Object.hash(shape, color, wear, tilt);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerStampShape>('shape', shape))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('wear', wear, defaultValue: 0.0))
      ..add(DoubleProperty('tilt', tilt, defaultValue: null));
  }
}

/// A slip's tear line: where a receipt's stub and a ticket's halves part.
enum LedgerSlipEdge {
  /// Punched holes (Ledger's own).
  perforated,

  /// A torn edge.
  torn,

  /// Pinking shears' zigzag.
  pinked,

  /// A deckled, softly waved edge.
  deckle,

  /// A plain rule.
  straight,
}

/// The book's marks, on [LedgerThemeData.marks]: the [leader] between a name
/// and its value, the [rules], the [paper], the [stamp] a seal is pressed
/// with and a slip's tear line ([slipEdge]). Ledger's own is [bankBook].
///
/// ```dart
/// LedgerThemeData.light().copyWith(marks: const LedgerMarks(leader: LedgerLeader.dashes, slipEdge: LedgerSlipEdge.pinked))
/// ```
@immutable
class LedgerMarks with Diagnosticable {
  /// The book's marks.
  const LedgerMarks({
    this.leader = LedgerLeader.dots,
    this.rules = const LedgerRules(),
    this.paper = const LedgerPaper(),
    this.stamp = const LedgerStamp(),
    this.slipEdge = LedgerSlipEdge.perforated,
  });

  /// Ledger's own: dot leaders, a double rule over totals, plain paper with
  /// its rosette watermark, a round stamp and punched tear lines.
  static const LedgerMarks bankBook = LedgerMarks();

  /// The leader between a name and its value.
  final LedgerLeader leader;

  /// The rules over and under totals, and the margin rule.
  final LedgerRules rules;

  /// The paper's grain, guilloche and watermark.
  final LedgerPaper paper;

  /// The stamp a seal is pressed with.
  final LedgerStamp stamp;

  /// A slip's tear line.
  final LedgerSlipEdge slipEdge;

  /// These marks with the given values replaced.
  LedgerMarks copyWith({
    LedgerLeader? leader,
    LedgerRules? rules,
    LedgerPaper? paper,
    LedgerStamp? stamp,
    LedgerSlipEdge? slipEdge,
  }) => LedgerMarks(
    leader: leader ?? this.leader,
    rules: rules ?? this.rules,
    paper: paper ?? this.paper,
    stamp: stamp ?? this.stamp,
    slipEdge: slipEdge ?? this.slipEdge,
  );

  /// Between [a] and [b].
  static LedgerMarks lerp(LedgerMarks a, LedgerMarks b, double t) =>
      identical(a, b)
      ? a
      : LedgerMarks(
          leader: LedgerLeader.lerp(a.leader, b.leader, t),
          rules: LedgerRules.lerp(a.rules, b.rules, t),
          paper: LedgerPaper.lerp(a.paper, b.paper, t),
          stamp: LedgerStamp.lerp(a.stamp, b.stamp, t),
          slipEdge: t < .5 ? a.slipEdge : b.slipEdge,
        );

  @override
  bool operator ==(Object other) =>
      other is LedgerMarks &&
      other.leader == leader &&
      other.rules == rules &&
      other.paper == paper &&
      other.stamp == stamp &&
      other.slipEdge == slipEdge;

  @override
  int get hashCode => Object.hash(leader, rules, paper, stamp, slipEdge);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LedgerLeader>('leader', leader))
      ..add(DiagnosticsProperty<LedgerRules>('rules', rules))
      ..add(DiagnosticsProperty<LedgerPaper>('paper', paper))
      ..add(DiagnosticsProperty<LedgerStamp>('stamp', stamp))
      ..add(EnumProperty<LedgerSlipEdge>('slipEdge', slipEdge));
  }
}
