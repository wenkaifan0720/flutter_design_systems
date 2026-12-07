/// Frosted's meters: the prism track of bands with its labels, pace tick and
/// scale and the legend under it, bars and tubes, a pane's meter, the over
/// bar, compare and merchant bars, in against out, a split's shares, the
/// statement's timeline, the visit strip, the due line, balance changes,
/// the route beam and the done mark.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../localizations.dart';
import '../../parts/cap.dart';
import '../../parts/face.dart';
import '../../parts/pane_words.dart';
import '../../theme.dart';
import '../marks/marks.dart';
import '../money/money.dart';

import 'package:ui_core/ui_core.dart';

import '../../parts/shared_words.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

// The source's inks and hues the CSS names in place, which the theme has no
// role for; its whites and its ink's hairlines are the theme's sheens
// (FrostedSheens), so the dark appearance has its own.
// metric: the kept band's far stop, the money-in green at .22, and its ring
// at .16 (`.seg--kept`).
const Color _keptTo = Color(0x3840A874);
const Color _keptRing = Color(0x2940A874);
// metric: the done mark's glow (#6BD1D2 at .34 to nothing) and its rings'
// stops (#7FD2B0, #A9AEF0, #6BD1D2: the SVG's own) at .75/.52/.32/.18
// (`.done-rings`); the check's halo is the sheens' (`.done-check`).
const Color _doneGlow = Color(0x576BD1D2);
const List<Color> _doneRingStops = [
  Color(0xFF7FD2B0),
  Color(0xFFA9AEF0),
  Color(0xFF6BD1D2),
];
const List<double> _doneRingRadii = [58, 78, 98, 118];
const List<double> _doneRingOpacities = [0.75, 0.52, 0.32, 0.18];
const double _doneRingsBox = 240;
const double _doneRingStroke = 1.5;
// metric: the due line's rule, the pane's ink at .28, and its words in the
// hue's note ink (`.due-line::before`, `.due-l`).
const double _dueRuleOpacity = 0.28;
// metric: the width a track lays itself across when its parent sets none
// (a Wrap); in a column it fills the width it is given.
const double _looseWidth = 320;
// metric: a legend's fixed rows per column (`.legend` repeat(4, auto)) and
// a three-across legend's entries per row (`.legend--3`).
const int _legendRows = 4;

/// The space over and under an allocation's legend row on the desktop.
const double _allocationRowInset = 10;

/// An allocation legend's name size (medium, on a 1.2 line).
const double _allocationName = 14;
const int _legendAcross = 3;
// metric: merchant cards across on the desktop (`.a-tm .merchants`).
// metric: compare rows 16 apart, a row's head 8 over its tube, the head's
// name and amount 12 apart (`.cmp`, `.cmp-r`, `.cmp-h`).
// metric: merchant rows 2 apart on a phone (`.merchants`).
// metric: the statement's closed bead ring 2.5, its due bead ring 1.5
// (`.stl-n--closed`, `.stl-n--due`).
// metric: the due line's second bead ring, 1.5 of the hue (`.due-line i + i`).
const double _dueBeadRing = 1.5;
// metric: a frozen card's limit stands at .45 (`.lim--off`).
const double _limitOffOpacity = 0.45;

/// A top-down sheen: [color] at the top fading to nothing at [stop].
LinearGradient _topSheen(Color color, double stop) => LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [color, color.withValues(alpha: 0)],
  stops: [0, stop],
);

/// A single line of words that clips instead of wrapping.
/// [_line] for a slot that takes a widget: a [Text] set as [_line] sets
/// words, any other widget as given.
Widget _lineOf(
  BuildContext context,
  Widget words,
  TextStyle style, {
  TextAlign? align,
}) => frostedText(
  context,
  words,
  style,
  maxLines: 1,
  softWrap: false,
  overflow: TextOverflow.clip,
  textAlign: align,
);

Widget _line(
  String text,
  TextStyle style, {
  TextAlign? align,
  TextDirection? direction,
}) => Text(
  text,
  style: style,
  maxLines: 1,
  softWrap: false,
  overflow: TextOverflow.clip,
  textAlign: align,
  textDirection: direction,
);

/// The width [constraints] give, or the loose width when they give none.
double _widthOf(BoxConstraints constraints) =>
    constraints.hasBoundedWidth ? constraints.maxWidth : _looseWidth;

// ---------------------------------------------------------------------------
// The prism track
// ---------------------------------------------------------------------------

/// How tall a [FrostedTrack] stands.
enum FrostedTrackSize {
  /// 40 tall, 56 on the desktop: a page's own track, its bands wide enough for
  /// a [FrostedSegmentLabel].
  large,

  /// 16 tall: a tile's track under its figures.
  small,

  /// 10 tall: a balance change's.
  extraSmall;

  /// The track's height at [context].
  double heightIn(BuildContext context) => switch (this) {
    FrostedTrackSize.large =>
      FrostedBreakpoints.isWide(context)
          ? FrostedChromeMetrics.frostedTrackWide
          : FrostedChromeMetrics.frostedTrack,
    FrostedTrackSize.small => FrostedChromeMetrics.frostedTrackSmall,
    FrostedTrackSize.extraSmall => FrostedChromeMetrics.frostedTrackLeast,
  };

  /// How far the pace tick reaches past the track's edges.
  double get reach => this == FrostedTrackSize.large
      ? FrostedChromeMetrics.paceReach
      : FrostedChromeMetrics.paceReachSmall;
}

/// What a band of a [FrostedTrack] is made of.
enum FrostedBandVariant {
  /// The hue's own band: its a to b under a top sheen.
  hue,

  /// A part of the hue in its tint: the rest of a category beside the record's
  /// merchant.
  part,

  /// What is left of a whole, in the tint: a goal's space.
  left,

  /// What came in and stayed, in the money-in tint.
  kept,

  /// Money leaving an account, white over the hue's edge.
  leave,

  /// Money arriving, the hue's b to a under a brighter sheen.
  arrive,
}

/// Where a [FrostedSegmentLabel] sits in its band.
enum FrostedSegmentAlign {
  /// At the band's start, 10 in (16 in the first band).
  start,

  /// At the band's end, 16 in: a split's second share.
  end,
}

/// One band of a [FrostedTrack]: its [weight] (the amount it stands for, the
/// track dividing its width by the weights), its [hue], what it is made of
/// and the text a screen reader says for it.
///
/// ```dart
/// FrostedBand(412.36, hue: t.hues.orchid, name: 'Groceries')
/// ```
@immutable
final class FrostedBand {
  /// Creates a [FrostedBand].
  const FrostedBand(
    this.weight, {
    this.hue,
    this.variant = FrostedBandVariant.hue,
    this.name,
    this.label,
    this.key,
  });

  /// The amount the band stands for; its share of the track's width.
  final num weight;

  /// The band's hue; the prism's when none (a left or kept band needs
  /// none).
  final FrostedHue? hue;

  /// What the band is made of.
  final FrostedBandVariant variant;

  /// What the band is called, for the track's semantics.
  final String? name;

  /// Words laid inside the band: a [FrostedSegmentLabel].
  final Widget? label;

  /// A key for the band's box, so a test or an animation can find it.
  final Key? key;
}

/// The text inside a band of a [FrostedTrack]: a name 500 12 over an amount
/// 600 14 in the display style, in the band's deep text colour.
///
/// ```dart
/// FrostedSegmentLabel('You', '\$14.00')
/// ```
class FrostedSegmentLabel extends StatelessWidget {
  /// Creates a [FrostedSegmentLabel].
  const FrostedSegmentLabel(
    this.name,
    this.amount, {
    this.align = FrostedSegmentAlign.start,
    Color? color,
    @Deprecated('Use color. This was deprecated in frosted_ui 4.1.0.')
    Color? ink,
    this.style,
    super.key,
  }) : color = color ?? ink;

  /// The share's name.
  final String name;

  /// The share's amount, already formatted.
  final String amount;

  /// Which end of the band the text sits at.
  final FrostedSegmentAlign align;

  /// The text colour; the band's deep text colour when null.
  final Color? color;

  /// The same as [color].
  @Deprecated('Use color. This was deprecated in frosted_ui 4.1.0.')
  Color? get ink => color;

  /// This part's style, over the theme's `components.meter`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final color =
        this.color ??
        DefaultTextStyle.of(context).style.color ??
        t.colorScheme.textPrimary;
    final start = align == FrostedSegmentAlign.start;
    final lines = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: start
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      spacing: FrostedChromeMetrics.frostedLabelGap,
      children: [
        _line(name, t.textTheme.labelSmall.c(color)),
        _line(
          amount,
          t.textTheme.labelLarge.display.tabular.tracked(-0.01).c(color),
        ),
      ],
    );
    // The band is as tall as its track: at large text the two lines shrink
    // to fit its height rather than run past its foot. Their width stays the
    // band's, so a narrow band still clips them at its end, as the source.
    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: start
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: box.hasBoundedWidth
            ? SizedBox(width: box.maxWidth, child: lines)
            : lines,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('name', name))
      ..add(StringProperty('amount', amount))
      ..add(
        EnumProperty<FrostedSegmentAlign>(
          'align',
          align,
          defaultValue: FrostedSegmentAlign.start,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The pace tick across a track or a tube: a 1.5 wide line of the pace text colour in a
/// 1.5 ring of the track's white, reaching past both edges.
///
/// ```dart
/// FrostedPaceTick(height: 20)
/// ```
class FrostedPaceTick extends StatelessWidget {
  /// Creates a [FrostedPaceTick].
  const FrostedPaceTick({this.height, this.style, super.key});

  /// The tick's height; null fills what its parent gives.
  final double? height;

  /// This part's style, over the theme's `components.meter`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    return SizedBox(
      width: FrostedChromeMetrics.paceTick,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.colorScheme.paceTick,
          borderRadius: BorderRadius.circular(FrostedCorners.rFull),
          boxShadow: [
            BoxShadow(
              color: t.colorScheme.paceTickRing,
              spreadRadius: FrostedChromeMetrics.paceRing,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('height', height, defaultValue: null));
  }
}

/// The captions under a track: one at each end in the caption's type unless
/// they set their own, each its own width while both fit and both narrowed in
/// proportion when they do not (the flex row's shrink, so a long start keeps
/// the line a short end leaves it), 16 tall at least, and the pace's label
/// anchored 8 before its tick.
///
/// ```dart
/// FrostedScale(start: Text('\$0'), paceAt: 212, paceLabel: 'Budget \$250')
/// ```
class FrostedScale extends StatelessWidget {
  /// Creates a [FrostedScale].
  const FrostedScale({
    this.start,
    this.trailing,
    this.paceAt,
    this.paceLabel,
    this.style,
    super.key,
  });

  /// The caption at the start.
  final Widget? start;

  /// The caption at the end.
  final Widget? trailing;

  /// Where the pace tick stands, in logical px from the start.
  final double? paceAt;

  /// The pace's words, their end 8 before the tick.
  final String? paceLabel;

  /// This part's style, over the theme's `components.meter`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: FrostedChromeMetrics.frostedScaleHeight,
          ),
          child: DefaultTextStyle.merge(
            style: t.textTheme.labelMedium,
            child: _ScaleEnds(
              children: [
                start ?? const SizedBox.shrink(),
                trailing ?? const SizedBox.shrink(),
              ],
            ),
          ),
        ),
        if (paceAt != null && paceLabel != null)
          PositionedDirectional(
            start: paceAt! - FrostedChromeMetrics.paceLabelGap,
            top: 0,
            child: FractionalTranslation(
              translation: Offset(rtl ? 1 : -1, 0),
              child: _line(
                paceLabel!,
                t.textTheme.labelMedium.c(t.colorScheme.textPrimary),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('paceAt', paceAt, defaultValue: null))
      ..add(StringProperty('paceLabel', paceLabel, defaultValue: null));
  }
}

/// A scale's two ends across its width: each its own width while
/// both fit, the first at the start and the last at the end, both at the
/// top; when they do not fit, both narrowed in proportion to their own
/// widths. Unbounded, each keeps
/// its own width.
class _ScaleEnds extends MultiChildRenderObjectWidget {
  const _ScaleEnds({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScaleEnds(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScaleEnds renderObject,
  ) => renderObject.direction = Directionality.of(context);
}

class _ScaleEndsData extends ContainerBoxParentData<RenderBox> {}

class _RenderScaleEnds extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ScaleEndsData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ScaleEndsData> {
  _RenderScaleEnds(this._direction);

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ScaleEndsData) {
      child.parentData = _ScaleEndsData();
    }
  }

  /// Each end's width in [width]: its own while all fit, else its share of
  /// [width] in proportion to its own.
  List<double> _widths(double width) {
    final own = [
      for (final c in getChildrenAsList())
        c.getMaxIntrinsicWidth(double.infinity),
    ];
    final total = own.fold(0.0, (a, b) => a + b);
    if (!width.isFinite || total <= width) return own;
    return [for (final w in own) width * w / total];
  }

  double _extent(BoxConstraints c, List<double> widths) =>
      c.hasBoundedWidth ? c.maxWidth : widths.fold(0.0, (a, b) => a + b);

  @override
  double computeMinIntrinsicWidth(double height) {
    var sum = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      sum += c.getMinIntrinsicWidth(height);
    }
    return sum;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var sum = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      sum += c.getMaxIntrinsicWidth(height);
    }
    return sum;
  }

  double _tallest(double width, double Function(RenderBox, double) measure) {
    final widths = _widths(width);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      h = math.max(h, measure(c, widths[i++]));
    }
    return h;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = _widths(constraints.maxWidth);
    final h = _tallest(
      constraints.maxWidth,
      (c, w) => c.getDryLayout(BoxConstraints(maxWidth: w)).height,
    );
    return constraints.constrain(Size(_extent(constraints, widths), h));
  }

  @override
  void performLayout() {
    final widths = _widths(constraints.maxWidth);
    final extent = _extent(constraints, widths);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      c.layout(BoxConstraints(maxWidth: widths[i++]), parentUsesSize: true);
      h = math.max(h, c.size.height);
    }
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final w = c.size.width;
      // The first at the start; the last (when there are two) at the end.
      final x = c == firstChild ? 0.0 : extent - w;
      (c.parentData! as _ScaleEndsData).offset = Offset(
        _direction == TextDirection.rtl ? extent - x - w : x,
        0,
      );
    }
    size = constraints.constrain(Size(extent, h));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The prism track: one glass tube of bands joined by white hairlines, each
/// band's width its weight's share of the whole, a pace tick where a budget
/// stands and captions under it. Frosted's signature.
///
/// ```dart
/// FrostedTrack(bands: [FrostedBand(20860, hue: t.hues.azure, name: 'Emergency fund'), FrostedBand(5460, variant: FrostedBandVariant.left, name: 'to go')])
/// ```
class FrostedTrack extends StatelessWidget {
  /// Creates a [FrostedTrack].
  const FrostedTrack({
    required this.bands,
    this.size = FrostedTrackSize.large,
    this.pace,
    this.paceLabel,
    this.scaleStart,
    this.scaleEnd,
    this.scaleGap = FrostedChromeMetrics.frostedScaleGap,
    this.label,
    this.style,
    super.key,
  });

  /// The bands, start to end.
  final List<FrostedBand> bands;

  /// How tall the track is.
  final FrostedTrackSize size;

  /// Where the pace tick stands, as a fraction of the bands' whole; null
  /// draws none.
  final double? pace;

  /// The pace's caption under the track, its end before the tick.
  final String? paceLabel;

  /// The caption at the scale's start.
  final Widget? scaleStart;

  /// The caption at the scale's end.
  final Widget? scaleEnd;

  /// The space between the track and its scale: 10, 8 in Activity's flow.
  final double scaleGap;

  /// What a screen reader says; the named bands and their shares when
  /// null.
  final String? label;

  double get _total => bands.fold<double>(
    0,
    (sum, band) => sum + math.max(0, band.weight.toDouble()),
  );

  String _words() {
    final total = _total;
    final parts = <String>[
      for (final band in bands)
        if (band.name != null)
          total > 0
              ? '${band.name} ${FrostedFormat.percent(math.max(0, band.weight), total)}%'
              : band.name!,
    ];
    return parts.join(', ');
  }

  /// This part's style, over the theme's `components.meter`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final height = size.heightIn(context);
    final total = _total;
    // An app's outline for the track: the track takes it, and the bands at
    // its two ends take it on their outer ends (their joins square), so the
    // bands run with the track; nothing given, the look's round ends.
    final layers = FrostedStyleLayers(
      style,
      t.components.meter,
      const <WidgetState>{},
      t,
    );
    final textDirection = Directionality.of(context);
    OutlinedBorder? cutOf({required bool starts, required bool ends}) =>
        layers.within(
          FrostedCorners.full,
          own: 0,
          by: 0,
          starts: starts,
          ends: ends,
          height: height,
          direction: textDirection,
        );
    final trackCut = cutOf(starts: true, ends: true);
    final hasScale =
        scaleStart != null || scaleEnd != null || paceLabel != null;
    return Semantics(
      label: label ?? _words(),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = _widthOf(constraints);
          final n = bands.length;
          final gaps = FrostedChromeMetrics.frostedGap * math.max(0, n - 1);
          final room = math.max(0.0, width - gaps);
          final shares = [
            for (final band in bands)
              total > 0
                  ? math.max(0, band.weight.toDouble()) / total
                  : (n == 0 ? 0.0 : 1 / n),
          ];
          double? tickX;
          if (pace != null && n > 0) {
            final f = pace!.clamp(0.0, 1.0);
            var before = 0;
            var reached = 0.0;
            for (var i = 0; i < n - 1; i++) {
              reached += shares[i];
              if (reached < f) {
                before++;
              } else {
                break;
              }
            }
            tickX = room * f + before * FrostedChromeMetrics.frostedGap;
          }
          final track = SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: trackCut == null
                        ? BoxDecoration(
                            color: t.glass.track,
                            borderRadius: BorderRadius.circular(
                              FrostedCorners.rFull,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: t.glass.trackEdge,
                                spreadRadius: FrostedChromeMetrics.outline,
                              ),
                            ],
                          )
                        : ShapeDecoration(
                            color: t.glass.track,
                            shape: trackCut,
                            shadows: [
                              BoxShadow(
                                color: t.glass.trackEdge,
                                spreadRadius: FrostedChromeMetrics.outline,
                              ),
                            ],
                          ),
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < n; i++) ...[
                        if (i > 0)
                          const SizedBox(
                            width: FrostedChromeMetrics.frostedGap,
                          ),
                        if (i == n - 1)
                          Expanded(
                            child: _BandBox(
                              key: bands[i].key,
                              band: bands[i],
                              first: i == 0,
                              last: true,
                              cut: cutOf(starts: i == 0, ends: true),
                            ),
                          )
                        else
                          SizedBox(
                            width: room * shares[i],
                            child: _BandBox(
                              key: bands[i].key,
                              band: bands[i],
                              first: i == 0,
                              last: false,
                              cut: i == 0
                                  ? cutOf(starts: true, ends: false)
                                  : null,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                if (tickX != null)
                  PositionedDirectional(
                    start: tickX - FrostedChromeMetrics.paceTick / 2,
                    top: -size.reach,
                    bottom: -size.reach,
                    child: const FrostedPaceTick(),
                  ),
              ],
            ),
          );
          if (!hasScale) return track;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: scaleGap,
            children: [
              track,
              FrostedScale(
                start: scaleStart,
                trailing: scaleEnd,
                paceAt: tickX,
                paceLabel: paceLabel,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedBand>('bands', bands))
      ..add(
        EnumProperty<FrostedTrackSize>(
          'size',
          size,
          defaultValue: FrostedTrackSize.large,
        ),
      )
      ..add(DoubleProperty('pace', pace, defaultValue: null))
      ..add(StringProperty('paceLabel', paceLabel, defaultValue: null))
      ..add(
        DoubleProperty(
          'scaleGap',
          scaleGap,
          defaultValue: FrostedChromeMetrics.frostedScaleGap,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// One band's box: its fill by its style, its corners at the track's ends,
/// its label inset and clipped.
class _BandBox extends StatelessWidget {
  const _BandBox({
    required this.band,
    required this.first,
    required this.last,
    this.cut,
    super.key,
  });

  final FrostedBand band;
  final bool first;
  final bool last;

  // An app's outline at the track's ends, the joins square; null keeps the
  // look's round ends.
  final OutlinedBorder? cut;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final hue = band.hue ?? t.hues.iris;
    const full = Radius.circular(FrostedCorners.rFull);
    final radius = BorderRadiusDirectional.horizontal(
      start: first ? full : Radius.zero,
      end: last ? full : Radius.zero,
    ).resolve(Directionality.of(context));
    Widget? child;
    if (band.label != null) {
      final atEnd =
          band.label is FrostedSegmentLabel &&
          (band.label! as FrostedSegmentLabel).align == FrostedSegmentAlign.end;
      child = Padding(
        padding: EdgeInsetsDirectional.only(
          start: first
              ? FrostedChromeMetrics.frostedLabelInsetEnd
              : FrostedChromeMetrics.frostedLabelInset,
          end: atEnd
              ? FrostedChromeMetrics.frostedLabelInsetEnd
              : FrostedChromeMetrics.frostedLabelInset,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: hue.foregroundDeep),
          child: band.label!,
        ),
      );
    }
    return switch (band.variant) {
      FrostedBandVariant.hue => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        gradients: [hue.band, _topSheen(t.sheens.bandSheen, 0.55)],
        sheen: t.sheens.bandLight,
        edge: t.sheens.bandShade,
        edges: const EdgeInsets.only(bottom: FrostedChromeMetrics.outline),
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.part => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        color: hue.tintSolid,
        ring: hue.edge,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.left => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        color: t.glass.tint,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.kept => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        gradients: [
          LinearGradient(colors: [t.colorScheme.moneyInTint, _keptTo]),
        ],
        ring: _keptRing,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.leave => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        color: t.sheens.leaveFill,
        ring: hue.edge,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.arrive => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        gradients: [
          LinearGradient(colors: [hue.b, hue.a]),
          _topSheen(t.sheens.arriveSheen, 0.7),
        ],
        ring: t.sheens.arriveRing,
        clipChild: true,
        child: child,
      ),
    };
  }
}

// ---------------------------------------------------------------------------
// The legend
// ---------------------------------------------------------------------------

/// How a [FrostedLegend] lays its entries.
enum FrostedLegendVariant {
  /// Two columns filled top to bottom, four rows each: Home's eight categories.
  columns,

  /// Three across, spread between the ends: the goals.
  threeColumns,

  /// Rows of swatch, name, share and amount: an allocation's kinds, where an
  /// account's month went.
  rows,

  /// Three across on a phone; on the desktop, rows with hairlines between in a
  /// side column, the name in the page text colour and the amount at the end: where the
  /// year's saving went.
  allocation,
}

class _LegendScope extends InheritedWidget {
  const _LegendScope({required this.variant, required super.child});

  final FrostedLegendVariant variant;

  static FrostedLegendVariant of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LegendScope>()?.variant ??
      FrostedLegendVariant.columns;

  @override
  bool updateShouldNotify(_LegendScope oldWidget) =>
      variant != oldWidget.variant;
}

/// `.part`'s line: 14px at 1.3.
const double _partLine = 18.2;

/// One entry of a [FrostedLegend]: the hue's swatch, the name and, under or
/// after it, the amount and the share.
///
/// ```dart
/// FrostedLegendEntry('Emergency fund', hue: t.hues.azure, amount: 20860)
/// ```
class FrostedLegendEntry extends StatelessWidget {
  /// Creates a [FrostedLegendEntry].
  const FrostedLegendEntry(
    this.name, {
    required this.hue,
    this.amount,
    this.share,
    this.part = false,
    this.current = false,
    this.style,
    super.key,
  });

  /// The entry's name.
  final String name;

  /// The entry's hue.
  final FrostedHue hue;

  /// The entry's amount, unsigned.
  final num? amount;

  /// The entry's share of the whole, as a percent.
  final int? share;

  /// Whether the swatch is the part tint.
  final bool part;

  /// Whether the entry is the record's own: its text in the primary text colour.
  final bool current;

  String get _words => [
    name,
    if (share != null) '$share%',
    if (amount != null) FrostedFormat.money(amount!),
  ].join(', ');

  /// This part's style, over the theme's `components.charts`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.charts],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final style = _LegendScope.of(context);
    final allocationRows =
        style == FrostedLegendVariant.allocation &&
        FrostedBreakpoints.isWide(context);
    final Widget entry;
    if (style == FrostedLegendVariant.rows || allocationRows) {
      final words = allocationRows
          ? t.textTheme.labelSmall
                .at(_allocationName)
                .line(_allocationName * 1.2)
                .c(t.colorScheme.textPrimary)
          // .part { font: 400 14px/1.3 }: an 18.2 line, the row's height.
          : current
          ? t.textTheme.bodyMedium.medium
                .c(t.colorScheme.textPrimary)
                .line(_partLine)
          : t.textTheme.bodyMedium
                .c(t.colorScheme.textSecondary)
                .line(_partLine);
      // `.part { gap: 10px }`; an allocation's row is `.lg`'s grid, its
      // columns 8 apart (`.lg { column-gap: 8px }`: at 10 its names stood 2
      // right).
      entry = Row(
        spacing: allocationRows
            ? FrostedChromeMetrics.legendSwatchGap
            : FrostedChromeMetrics.partGap,
        children: [
          FrostedSwatch(hue, part: part),
          Expanded(
            child: Text(
              name,
              style: words,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (share != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: FrostedChromeMetrics.partShareGap,
              ),
              child: Text('$share%', style: t.textTheme.labelMedium),
            ),
          if (amount != null)
            FrostedAmount(
              amount!,
              signed: false,
              size: allocationRows
                  ? FrostedAmountSize.regular
                  : FrostedAmountSize.small,
              color: t.colorScheme.textPrimary,
            ),
        ],
      );
    } else {
      final nameStyle = t.textTheme.labelSmall
          .c(t.colorScheme.textSecondary)
          .line(14.4);
      // As wide as its words: the three-across legend spreads entries by
      // their own widths; a column of the grid gives a tight width anyway.
      entry = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedChromeMetrics.legendSwatchGap,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: (14.4 - FrostedChromeMetrics.swatch) / 2,
            ),
            child: FrostedSwatch(hue, part: part),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedChromeMetrics.legendLineGap,
              children: [
                Text(
                  name,
                  style: nameStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (amount != null)
                  FrostedAmount(
                    amount!,
                    signed: false,
                    textAlign: TextAlign.start,
                  ),
              ],
            ),
          ),
        ],
      );
    }
    return Semantics(label: _words, excludeSemantics: true, child: entry);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('name', name))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(DiagnosticsProperty<num>('amount', amount, defaultValue: null))
      ..add(IntProperty('share', share, defaultValue: null))
      ..add(FlagProperty('part', value: part, ifTrue: 'part'))
      ..add(FlagProperty('current', value: current, ifTrue: 'current'));
  }
}

/// The legend under a [FrostedTrack]: what each band is, as the track's hues,
/// names and amounts.
///
/// ```dart
/// FrostedLegend(variant: FrostedLegendVariant.threeColumns, children: [FrostedLegendEntry('Emergency fund', hue: t.hues.azure, amount: 20860)])
/// ```
class FrostedLegend extends StatelessWidget {
  /// Creates a [FrostedLegend].
  const FrostedLegend({
    required this.children,
    this.variant = FrostedLegendVariant.columns,
    this.style,
    super.key,
  });

  /// The entries, in the bands' order.
  final List<FrostedLegendEntry> children;

  /// How the entries lie.
  final FrostedLegendVariant variant;

  /// This part's style, over the theme's `components.charts`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.charts],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final Widget body;
    switch (variant) {
      case FrostedLegendVariant.columns:
        final columns = <List<Widget>>[];
        for (var i = 0; i < children.length; i += _legendRows) {
          columns.add(
            children.sublist(i, math.min(i + _legendRows, children.length)),
          );
        }
        if (columns.length < 2) columns.add(const <Widget>[]);
        body = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: FrostedChromeMetrics.legendColumnGap,
          children: [
            for (final column in columns)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: FrostedChromeMetrics.legendRowGap,
                  children: column,
                ),
              ),
          ],
        );
      case FrostedLegendVariant.threeColumns:
        body = _three();
      case FrostedLegendVariant.allocation:
        if (!FrostedBreakpoints.isWide(context)) {
          body = _three();
        } else {
          final t = FrostedTheme.pageOf(context);
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // `.lg { padding: 10px 0 } .lg + .lg { border-top: 1px }`: the
              // rule is the lower row's own, over its 10 (a decoration
              // alone takes no room: every row stood 1 short).
              for (var i = 0; i < children.length; i++)
                Container(
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : Border(
                            top: BorderSide(
                              color: t.colorScheme.border,
                              width: FrostedChromeMetrics.outline,
                            ),
                          ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: _allocationRowInset,
                  ),
                  child: children[i],
                ),
            ],
          );
        }
      case FrostedLegendVariant.rows:
        body = Padding(
          padding: const EdgeInsets.only(top: FrostedChromeMetrics.partsTop),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.partsGap,
            children: children,
          ),
        );
    }
    return _LegendScope(variant: variant, child: body);
  }

  /// Three across, spread between the ends: each entry at its own width
  /// and the free space shared between them, never under
  /// [FrostedChromeMetrics.legendColumnGap]. Three that cannot fit in a row
  /// break onto the next; every
  /// row of three is 12 under the one before.
  Widget _three() {
    final rows = <List<Widget>>[];
    for (var i = 0; i < children.length; i += _legendAcross) {
      rows.add(
        children.sublist(i, math.min(i + _legendAcross, children.length)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostedChromeMetrics.legendRowGap,
      children: [
        for (final row in rows)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: FrostedChromeMetrics.legendColumnGap,
            runSpacing: FrostedChromeMetrics.legendRowGap,
            children: row,
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedLegendEntry>('children', children))
      ..add(
        EnumProperty<FrostedLegendVariant>(
          'variant',
          variant,
          defaultValue: FrostedLegendVariant.columns,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Bars, tubes and meters
// ---------------------------------------------------------------------------

/// What a [FrostedBar] is drawn as.
enum FrostedBarVariant {
  /// 6 tall on the tint: a merchant's share.
  bar,

  /// 4 tall on the tint: a merchant's share in a row.
  thin,

  /// 8 tall, the track's glass with a highlighted top edge: a goal's, a month's against
  /// the one before.
  tube,

  /// 12 tall: a card's limit.
  tubeLarge;

  double get _height => switch (this) {
    FrostedBarVariant.bar => FrostedChromeMetrics.bar,
    FrostedBarVariant.thin => FrostedChromeMetrics.barThin,
    FrostedBarVariant.tube => FrostedChromeMetrics.tube,
    FrostedBarVariant.tubeLarge => FrostedChromeMetrics.tubeLarge,
  };

  bool get _glass =>
      this == FrostedBarVariant.tube || this == FrostedBarVariant.tubeLarge;
}

/// A share of a whole as one bar of the hue: a goal's saved, a card's used
/// limit, a merchant's share of a category; a tick where a budget stands and a
/// caption at each end when asked.
///
/// ```dart
/// FrostedBar(0.71, hue: t.hues.sunset)
/// ```
class FrostedBar extends StatelessWidget {
  /// Creates a [FrostedBar].
  const FrostedBar(
    this.fraction, {
    required this.hue,
    this.variant = FrostedBarVariant.tube,
    this.tick,
    this.scaleStart,
    this.scaleEnd,
    this.dimmed = false,
    this.label,
    this.style,
    super.key,
  }) : assert(fraction >= 0, 'A bar\'s fill is not negative.');

  /// The share filled, 0 to 1.
  final double fraction;

  /// The fill's hue.
  final FrostedHue hue;

  /// What the bar is drawn as.
  final FrostedBarVariant variant;

  /// Where the tick stands, 0 to 1; null draws none.
  final double? tick;

  /// The caption at the scale's start, 8 under the bar.
  final String? scaleStart;

  /// The caption at the scale's end.
  final String? scaleEnd;

  /// Whether the whole stands at .45: a frozen card's limit.
  final bool dimmed;

  /// What a screen reader says; the percent when null.
  final String? label;

  /// This part's style, over the theme's `components.meter`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final f = fraction.clamp(0.0, 1.0);
    final height = variant._height;
    const reach =
        (FrostedChromeMetrics.tubeTickHeight - FrostedChromeMetrics.tubeLarge) /
        2;
    final full = BorderRadius.circular(FrostedCorners.rFull);
    final track = DecoratedBox(
      decoration: BoxDecoration(
        color: variant._glass ? t.glass.track : t.glass.tint,
        borderRadius: full,
        boxShadow: variant._glass
            ? [
                BoxShadow(
                  color: t.sheens.tubeRing,
                  spreadRadius: FrostedChromeMetrics.outline,
                ),
              ]
            : null,
      ),
    );
    final fill = FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: f,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: full,
        gradients: [
          hue.band,
          if (variant._glass) _topSheen(t.sheens.tubeSheen, 0.6),
        ],
        sheen: variant._glass ? t.sheens.tubeLight : null,
      ),
    );
    Widget bar = LayoutBuilder(
      builder: (context, constraints) {
        final width = _widthOf(constraints);
        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: track),
              Positioned.fill(child: fill),
              if (tick != null)
                PositionedDirectional(
                  start:
                      width * tick!.clamp(0.0, 1.0) -
                      FrostedChromeMetrics.paceTick / 2,
                  top: -reach,
                  bottom: -reach,
                  child: const FrostedPaceTick(),
                ),
            ],
          ),
        );
      },
    );
    if (scaleStart != null || scaleEnd != null) {
      final caption = t.textTheme.labelMedium.line(
        FrostedChromeMetrics.overBarScale,
      );
      bar = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostedChromeMetrics.overBarScaleGap,
        children: [
          bar,
          SizedBox(
            // Grown with large text: a 14 row cut 200% words in half.
            height: frostedGrownHeight(
              context,
              FrostedChromeMetrics.overBarScale,
              caption,
            ),
            child: Stack(
              children: [
                if (scaleStart != null)
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    child: _line(scaleStart!, caption),
                  ),
                if (scaleEnd != null)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    child: _line(scaleEnd!, caption),
                  ),
              ],
            ),
          ),
        ],
      );
    }
    if (dimmed) {
      bar = Opacity(opacity: _limitOffOpacity, child: bar);
    }
    return Semantics(
      label: label ?? '${(f * 100).round()}%',
      excludeSemantics: true,
      child: bar,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('fraction', fraction))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(
        EnumProperty<FrostedBarVariant>(
          'variant',
          variant,
          defaultValue: FrostedBarVariant.tube,
        ),
      )
      ..add(DoubleProperty('tick', tick, defaultValue: null))
      ..add(StringProperty('scaleStart', scaleStart, defaultValue: null))
      ..add(StringProperty('scaleEnd', scaleEnd, defaultValue: null))
      ..add(FlagProperty('dimmed', value: dimmed, ifTrue: 'dimmed'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// How tall a [FrostedMeter] stands.
enum FrostedMeterSize {
  /// 4 tall: a meter under a tile's figures.
  regular,

  /// 3 tall: a small pane's meter.
  small,
}

/// A pane's meter: 4 tall (3 in a small pane) on a white track, the hue's band
/// filling its share; over its budget, the budget's share in the hue and the
/// rest in the over red, 1 apart.
///
/// ```dart
/// FrostedMeter(0.92, hue: t.hues.orchid)
/// ```
class FrostedMeter extends StatelessWidget {
  /// Creates a [FrostedMeter].
  const FrostedMeter(
    this.fraction, {
    required this.hue,
    this.over = false,
    this.size = FrostedMeterSize.regular,
    this.label,
    this.style,
    super.key,
  }) : assert(fraction >= 0, 'A meter\'s fill is not negative.');

  /// The share filled, 0 to 1: spent over budget, or over its budget the
  /// budget over what was spent.
  final double fraction;

  /// The fill's hue.
  final FrostedHue hue;

  /// Whether the pane is over its budget: no track, the rest in the over red.
  final bool over;

  /// How tall the meter stands: 4, or a small pane's 3.
  final FrostedMeterSize size;

  /// What a screen reader says; the percent when null.
  final String? label;

  /// This part's style, over the theme's `components.meter`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final f = fraction.clamp(0.0, 1.0);
    final height = size == FrostedMeterSize.small
        ? FrostedChromeMetrics.meterSmall
        : FrostedChromeMetrics.meter;
    const full = Radius.circular(FrostedCorners.rFull);
    final Widget meter;
    if (over) {
      meter = LayoutBuilder(
        builder: (context, constraints) {
          final width = _widthOf(constraints);
          final room = math.max(0.0, width - FrostedChromeMetrics.meterGap);
          return SizedBox(
            width: width,
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: room * f,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: hue.band,
                      borderRadius: const BorderRadiusDirectional.horizontal(
                        start: full,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: FrostedChromeMetrics.meterGap),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.colorScheme.over,
                      borderRadius: const BorderRadiusDirectional.horizontal(
                        end: full,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } else {
      meter = SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.colorScheme.meterTrack,
            borderRadius: BorderRadius.circular(FrostedCorners.rFull),
          ),
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: f,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: hue.band,
                borderRadius: BorderRadius.circular(FrostedCorners.rFull),
              ),
            ),
          ),
        ),
      );
    }
    return Semantics(
      label:
          label ??
          (over
              ? FrostedLocalizations.of(context).overBudget
              : RawWidgetsLocalizations.of(context).formatPercent(f)),
      excludeSemantics: true,
      child: meter,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('fraction', fraction))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(FlagProperty('over', value: over, ifTrue: 'over'))
      ..add(
        EnumProperty<FrostedMeterSize>(
          'size',
          size,
          defaultValue: FrostedMeterSize.regular,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Compare and merchant bars
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// In against out, the split
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The statement timeline, the visit strip, the due line
// ---------------------------------------------------------------------------

/// The month between two due days on a pane's minimum: a rule in the pane's text colour
/// from a dot of the hue (paid) to a white dot ringed in it (due next), their
/// words under each end.
///
/// ```dart
/// FrostedDueLine(hue: t.hues.periwinkle, start: Text('Paid Oct 1'), end: Text('Next due Nov 1'))
/// ```
class FrostedDueLine extends StatelessWidget {
  /// Creates a [FrostedDueLine].
  const FrostedDueLine({
    required this.hue,
    required this.start,
    required this.end,
    Color? color,
    @Deprecated('Use color. This was deprecated in frosted_ui 4.1.0.')
    Color? ink,
    this.style,
    super.key,
  }) : color = color ?? ink;

  /// The pane's hue.
  final FrostedHue hue;

  /// The text under the first dot.
  final Widget start;

  /// The text under the second dot.
  final Widget end;

  /// The rule's and the text colour; the surrounding text's, else the
  /// hue's text colour, when null.
  final Color? color;

  /// The same as [color].
  @Deprecated('Use color. This was deprecated in frosted_ui 4.1.0.')
  Color? get ink => color;

  /// This part's style, over the theme's `components.meter`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final color =
        this.color ??
        DefaultTextStyle.of(context).style.color ??
        hue.foreground;
    final words = t.textTheme.labelSmall
        .line(15)
        .c(frostedPaneQuiet(hue, color: color, note: true));
    const bead = FrostedChromeMetrics.dueBead;
    return Semantics(
      label: [?frostedPlainText(start), ?frostedPlainText(end)].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostedChromeMetrics.paneFooterGap,
        children: [
          SizedBox(
            height: FrostedChromeMetrics.dueLine,
            child: Stack(
              children: [
                PositionedDirectional(
                  start: FrostedChromeMetrics.dueInset,
                  end: FrostedChromeMetrics.dueInset,
                  top:
                      (FrostedChromeMetrics.dueLine -
                          FrostedChromeMetrics.outline) /
                      2,
                  height: FrostedChromeMetrics.outline,
                  child: ColoredBox(
                    color: color.withValues(alpha: color.a * _dueRuleOpacity),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: bead,
                      height: bead,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: hue.dot,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: bead,
                      height: bead,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: t.sheens.arriveRing,
                          border: Border.all(color: hue.a, width: _dueBeadRing),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: FrostedChromeMetrics.dueLabelGap,
            children: [
              Flexible(child: _lineOf(context, start, words)),
              Flexible(
                child: _lineOf(context, end, words, align: TextAlign.end),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(DiagnosticsProperty<Widget>('start', start))
      ..add(DiagnosticsProperty<Widget>('end', end))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Balance changes
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The route beam, the done mark
// ---------------------------------------------------------------------------

/// The mark at the head of a finished flow's page: four rings of the spectrum
/// fading outward over a soft glow, the check on the text colour act in a white halo in
/// the middle; 200 across, pulled 12 into the head above and 4 into the text
/// below.
///
/// ```dart
/// FrostedDoneMark()
/// ```
class FrostedDoneMark extends StatelessWidget {
  /// Creates a [FrostedDoneMark].
  const FrostedDoneMark({
    this.glyph = const FrostedGlyph(RawGlyph.check),
    this.label,
    this.style,
    super.key,
  });

  /// The glyph on the act.
  final Widget glyph;

  /// What a screen reader says.
  final String? label;

  /// This part's style, over the theme's `components.mark`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final label = this.label ?? FrostedSharedLocalizations.of(context).done;
    final t = FrostedTheme.pageOf(context);
    const art = FrostedChromeMetrics.doneArt;
    const pull =
        FrostedChromeMetrics.doneArtPullTop +
        FrostedChromeMetrics.doneArtPullBottom;
    // The art stands 200 tall but takes 16 less in the column: its top 12
    // above the box and its foot 4 below.
    const alignY =
        (-FrostedChromeMetrics.doneArtPullTop * 2) / (art - pull - art) - 1;
    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        height: art - pull,
        child: OverflowBox(
          alignment: const Alignment(0, alignY),
          minHeight: art,
          maxHeight: art,
          minWidth: art,
          maxWidth: art,
          child: SizedBox(
            width: art,
            height: art,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const CustomPaint(painter: _DoneRings()),
                Center(
                  child: SizedBox(
                    width: FrostedChromeMetrics.doneCheck,
                    height: FrostedChromeMetrics.doneCheck,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: t.colorScheme.buttonFill,
                        boxShadow: [
                          BoxShadow(
                            color: t.sheens.halo,
                            spreadRadius: FrostedChromeMetrics.doneCheckRing,
                          ),
                          ...t.shadows.button,
                        ],
                      ),
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: FrostedChromeMetrics.doneCheckGlyph,
                            color: t.colorScheme.onButton,
                          ),
                          child: glyph,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<Widget>(
          'glyph',
          glyph,
          defaultValue: const FrostedGlyph(RawGlyph.check),
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// The done mark's rings: a glow and four strokes of the spectrum, drawn at the box's size.
class _DoneRings extends CustomPainter {
  const _DoneRings();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _doneRingsBox;
    final centre = size.center(Offset.zero);
    final half = _doneRingsBox / 2 * scale;
    canvas.drawCircle(
      centre,
      half,
      Paint()
        ..shader = RadialGradient(
          colors: [_doneGlow, _doneGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: centre, radius: half)),
    );
    final shader =
        const LinearGradient(
          colors: _doneRingStops,
          stops: [0, 0.5, 1],
        ).createShader(
          Rect.fromLTWH(20 * scale, 20 * scale, 200 * scale, 200 * scale),
        );
    for (var i = 0; i < _doneRingRadii.length; i++) {
      canvas.drawCircle(
        centre,
        _doneRingRadii[i] * scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _doneRingStroke * scale
          ..shader = shader
          ..color = const Color(0xFF000000)
              .withValues(alpha: _doneRingOpacities[i]),
      );
    }
  }

  @override
  bool shouldRepaint(_DoneRings oldDelegate) => false;
}
