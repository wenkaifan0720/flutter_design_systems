import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/bleed.dart';
import '../../parts/corner.dart';
import '../../parts/own_pointer.dart';
import '../../parts/cap.dart';
import '../../parts/chosen_plate.dart';
import '../../parts/css_shadow.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/ink_on.dart';
import '../../parts/key_focus.dart';
import '../../parts/measure.dart';
import '../../parts/one_choice.dart';
import '../../parts/own_size.dart';
import '../../parts/press_face.dart';
import '../../parts/sliding_pill.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../structure/structure.dart';

import 'package:ui_core/ui_core.dart';

import '../../parts/words.dart';

// metric: `.switch .arr.off { opacity: .6 }`, the month switch's arrow with
// nowhere to go (no FrostedChromeMetrics constant names it).

// metric: `.field .seg-ctl span { font-size: 14px }`, the filled segmented
// control's word (FrostedChromeMetrics names its height, not its size).
const double _segmentFillWord = 14;

// metric: `.qamts { grid-template-columns: repeat(3, minmax(0, 1fr)) }`,
// the quick amounts' columns (FrostedChromeMetrics names the gap, not the
// count).

// metric: from 600 up a quick amount stands at least 112 wide,
// about what a phone's three take of a 358 column; the cells stay equal, as
// wide as the widest amount and its line.

// metric: from 600 up an icon well is 52 wide, about square on its 44
// height, as a phone's six share a 358 column.
const double _iconWellWide = 52;

// metric: from 600 up a quick action is at least 84 wide, as a phone's four
// share a 358 column.
const double _quickActionWide = 84;

// metric: from 600 up a way to move money is at least 240 wide; the two of
// a row equal, as wide as the widest word and line.

/// Keeps a group only as wide as its content in a window from 600 wide on, with
/// all cells as wide as the widest. In a narrower one the cells share the
/// width.
Widget _ownWidth(BuildContext context, Widget child) =>
    MediaQuery.sizeOf(context).width < frostedMeasureFrom
    ? child
    : Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: IntrinsicWidth(child: child),
      );

/// A thin line just outside a surface, which takes no space, in [color] or that
/// of the glass's edge.
BoxShadow _edge(FrostedThemeData t, [Color? color]) =>
    frostedShadow(color: color ?? t.glass.edge, spread: FrostedStrokes.regular);

/// A label above a group of choices in a form.
class _Labelled extends StatelessWidget {
  const _Labelled(this.label, {required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: FrostedChromeMetrics.fieldLabelGap,
    children: [
      ExcludeSemantics(
        child: Text(
          label,
          style: FrostedTheme.pageOf(context).textTheme.labelSmall.line(15.6),
        ),
      ),
      child,
    ],
  );
}

// ---------------------------------------------------------------------------
// Filter chips
// ---------------------------------------------------------------------------

/// A chip of a [FrostedFilterChipGroup].
@immutable
class FrostedFilterOption<T> {
  /// A chip with a [label] for a [value].
  const FrostedFilterOption(this.value, this.label, {this.key});

  /// The value that it stands for.
  final T value;

  /// Its label.
  final Widget label;

  /// Its key.
  final Key? key;
}

/// A row of chips to filter the list below it, of which one is selected. On a
/// phone the row scrolls.
///
/// Your app keeps the [value]; with null as [onChanged] the chips are disabled.
/// A screen reader reads a group of radio buttons.
///
/// ```dart
/// FrostedFilterChipGroup(options: const [FrostedFilterOption('all', Text('All')), FrostedFilterOption('in', Text('Money in')), FrostedFilterOption('out', Text('Money out'))], value: scope, onChanged: (v) => setState(() => scope = v))
/// ```
class FrostedFilterChipGroup<T> extends StatelessWidget {
  /// A row of chips for [options].
  const FrostedFilterChipGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The chips.
  final List<FrostedFilterOption<T>> options;

  /// The value of the selected chip.
  final T value;

  /// Called with the value of the pressed chip; null disables them.
  final ValueChanged<T>? onChanged;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.choiceGroup], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.choiceGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final label = semanticLabel ?? FrostedLocalizations.of(context).filters;
    final t = context.frostedTheme;
    // The chips' words grow with the reader's text, the pill by their extra
    // line, so they never fill it to the rim.
    final height = frostedGrownHeight(
      context,
      t.controlHeights.atDensity(t.density).small,
      t.textTheme.labelSmall,
    );
    Widget chip(FrostedFilterOption<T> item) {
      final on = item.value == value;
      // .fchip { height: 32px; padding: 0 10px; border-radius: 999px;
      //   background: rgba(255,255,255,.62);
      //   box-shadow: inset 0 0 0 1px rgba(21,21,45,.07);  (--line)
      //   font: 500 12px/1 var(--font-t); color: var(--ink-2) }
      // .fchip.on { background: var(--ink-fill); color: #fff;
      //   box-shadow: var(--ink-lift); font-weight: 600 }
      //   (--ink-lift: inset 0 1px 0 rgba(255,255,255,.14), the act's sheen,
      //   over 0 8px 18px -12px rgba(21,21,29,.7))
      // Each chip is a capsule of glass of its own and carries its own
      // chosen face: the chips are separate things, so nothing travels
      // between them. Choosing one fades its chosen glass in where it
      // stands (brighter glass, level with the chip: no outline, no lift)
      // while the chip left fades back to its faint glass.
      final corner = t.roundEnd(height / 2);
      final round = BorderRadius.circular(corner);
      // A chip is at least its touch target wide (the floor, 40), its
      // words centred: a short one ("All") in a wider target stood 6 past
      // the line's keyline, and its neighbours 12 further off.
      // Its words stand on its glass, chosen or not: the glass's ink where
      // the page's takes the backdrop's (FrostedPageForeground).
      final face = Container(
        height: height,
        constraints: BoxConstraints(
          minWidth: FrostedBreakpoints.hitTargetOf(context),
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: FrostedFade(
                opacity: on ? 0 : 1,
                child: FrostedGlass(
                  material: FrostedMaterial.pane,
                  radius: round,
                  ring: frostedLitEdge(t, t.colorScheme.border),
                ),
              ),
            ),
            Positioned.fill(
              child: FrostedFade(
                opacity: on ? 1 : 0,
                child: FrostedChosenPlate(radius: round),
              ),
            ),
            // The chip's box, as the alignment checks read it: the words
            // on its middle.
            FrostedGlass(
              material: FrostedMaterial.paint,
              radius: round,
              padding: const EdgeInsets.symmetric(
                horizontal: FrostedChromeMetrics.filterChipInset,
              ),
              child: Center(
                widthFactor: 1,
                child: FrostedEase<TextStyle>(
                  value: on
                      ? t.textTheme.labelSmall.semibold.c(
                          t.colorScheme.textPrimary,
                        )
                      : t.textTheme.labelSmall.c(t.colorScheme.textSecondary),
                  lerp: FrostedEase.textStyle,
                  builder: (context, words) => frostedText(
                    context,
                    item.label,
                    words,
                    maxLines: 1,
                    softWrap: false,
                    cap: true,
                    snapped: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      return FrostedPressable(
        key: item.key,
        onPressed: onChanged == null ? null : () => onChanged!(item.value),
        semanticLabel: frostedPlainText(item.label),
        selected: on,
        radius: corner,
        child: FrostedPageForegroundScope.onFill(context, face),
      );
    }

    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: FrostedChromeMetrics.filterChipGap,
      children: [for (final item in options) chip(item)],
    );
    // The row scrolls within its line, but a chip's glow, the chosen chip's
    // lift and a focus ring reach past it: its viewport stands
    // [FrostedChromeMetrics.stripReach] out above and below (and at its ends
    // on a desk), so it clips only what scrolls away, never a chip's shadow.
    const reach = FrostedChromeMetrics.stripReach;
    final Widget row;
    if (FrostedBreakpoints.isWide(context)) {
      row = LayoutBuilder(
        builder: (context, box) => box.hasBoundedWidth
            ? FrostedBleed(
                reach: reach,
                // No scrollbar over the chips, as over a strip of tabs.
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(reach),
                    child: chips,
                  ),
                ),
              )
            : chips,
      );
    } else {
      final gutter = FrostedBreakpoints.gutter(context);
      // The line stands as tall as a chip's touch target (the floor, 40),
      // the 32 chips centred in it; the viewport reaches past the
      // line only as far as the shadows reach past the targets.
      final lane = math.max(height, FrostedBreakpoints.hitTargetOf(context));
      final past = math.max(0.0, reach - (lane - height) / 2);
      // The row runs on under the page's gutters to the screen's edges, as
      // the source's does, the gutter its own padding: the first chip stands
      // on the keyline at rest, and one scrolled under a gutter is drawn,
      // tapped and outlined there.
      row = FrostedBleed(
        reach: past,
        across: gutter,
        child: SizedBox(
          height: lane + 2 * past,
          // No scrollbar over the chips, as over a strip of tabs.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: past),
              child: chips,
            ),
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      label: label,
      explicitChildNodes: true,
      child: FrostedDim(
        off: onChanged == null,
        child: FrostedOneChoice(child: row),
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
      ..add(IterableProperty<FrostedFilterOption<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Segmented control
// ---------------------------------------------------------------------------

/// A segment of a [FrostedSegmentedButton].
@immutable
class FrostedButtonSegment<T> {
  /// A segment with a [label] for a [value].
  const FrostedButtonSegment(this.value, this.label, {this.key});

  /// The value that it stands for.
  final T value;

  /// Its label.
  final Widget label;

  /// Its key.
  final Key? key;
}

/// A segmented control: a few choices side by side, of which one is selected,
/// as "1M, 3M, 1Y".
///
/// In a form [fill] makes it as wide as the other fields, and [labelled] shows
/// the [label] above it. When the labels don't fit, the segments are below each
/// other.
///
/// Your app keeps the [value]; with null as [onChanged] it is disabled. A
/// screen reader reads a group of radio buttons.
///
/// ```dart
/// FrostedSegmentedButton(segments: const [FrostedButtonSegment('1m', Text('1M')), FrostedButtonSegment('3m', Text('3M')), FrostedButtonSegment('1y', Text('1Y')), FrostedButtonSegment('all', Text('All'))], value: range, onChanged: (v) => setState(() => range = v), label: 'Range')
/// ```
class FrostedSegmentedButton<T> extends StatelessWidget {
  /// A control with [segments].
  const FrostedSegmentedButton({
    required this.segments,
    required this.value,
    required this.onChanged,
    required this.label,
    this.fill = false,
    this.labelled = false,
    this.style,
    super.key,
  });

  /// The segments.
  final List<FrostedButtonSegment<T>> segments;

  /// The value of the selected segment.
  final T value;

  /// Called with the value of the pressed segment; null disables it.
  final ValueChanged<T>? onChanged;

  /// Its name for a screen reader, shown above it with [labelled].
  final String label;

  /// Whether it is as wide as the space, as a field of a form, and the segments
  /// share the width. Otherwise it is as wide as its labels need.
  final bool fill;

  /// Whether [label] is shown above it.
  final bool labelled;

  /// Its style, over [FrostedComponentThemes.segmentedButton], for the
  /// segments, also in the state `selected`.
  ///
  /// The shape is that of the whole control, and the segments follow it. The
  /// height comes from `fixedSize` or `minimumSize`, and `maximumSize` limits
  /// it.
  ///
  /// ```dart
  /// FrostedSegmentedButton(
  ///   segments: segments,
  ///   value: range,
  ///   onChanged: setRange,
  ///   label: 'Range',
  ///   style: const FrostedStyle(
  ///     shape: WidgetStatePropertyAll(
  ///       RoundedRectangleBorder(
  ///         borderRadius: BorderRadius.all(Radius.circular(8)),
  ///       ),
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    // A filled strip shares its field's width among its segments at every
    // size, as a form's other fields take it; an unfilled one keeps to its
    // segments.
    final share = fill;
    final base = fill
        ? t.textTheme.labelSmall.at(_segmentFillWord)
        : t.textTheme.labelSmall;
    // The words grow with the reader's text, each segment by their extra
    // line.
    final layers = FrostedStyleLayers(
      style,
      t.components.segmentedButton,
      const <WidgetState>{},
      t,
    );
    final height = frostedGrownHeight(
      context,
      // The strip stands at the theme's medium height, filled or not; each
      // segment inside it its inset less.
      layers.heightOr(
        t.controlHeights.atDensity(t.density).medium -
            2 * FrostedChromeMetrics.segmentsInset,
      ),
      base,
    );
    // An app's shape or corners are the strip's. Each segment, and the plate
    // under the chosen one, runs concentric inside it, the strip's inset
    // less: a shape on every segment, corners on the strip's two ends (the
    // start ones at its start, the end ones at its end); the joins between
    // segments round as the look draws them.
    final band = layers.given(FrostedCorners.full);
    final textDirection = Directionality.of(context);
    OutlinedBorder? cutAt(int i) => layers.within(
      FrostedCorners.full,
      own: height / 2,
      by: FrostedChromeMetrics.segmentsInset,
      starts: layers.outline != null || i == 0,
      ends: layers.outline != null || i == segments.length - 1,
      height: height,
      direction: textDirection,
    );
    final cut = cutAt(0);
    final plateRadius = FrostedStyleLayers.radiusOf(cut, height, height / 2);
    Widget segment(int i, FrostedButtonSegment<T> item) {
      final on = item.value == value;
      Widget draw(Set<WidgetState> states) {
        final s = layers.at(states);
        // .seg-ctl span { height: 26px; min-width: 36px; padding: 0 10px;
        //   font: 500 12px/1 var(--font-t); color: var(--ink-2) }
        // .seg-ctl .on { background: #fff; color: var(--ink); font-weight: 600;
        //   box-shadow: var(--edge), 0 2px 6px -2px rgba(42,36,100,.18) }
        // .field .seg-ctl span { flex: 1 1 auto; height: 36px; font-size: 14px }
        var words = base;
        if (on) words = words.semibold.c(t.colorScheme.textPrimary);
        // Under a mouse in full ink.
        if (states.contains(WidgetState.hovered)) {
          words = words.c(t.colorScheme.textPrimary);
        }
        final word = Center(
          widthFactor: share ? null : 1,
          child: FrostedEase<TextStyle>(
            value: s.resolveTextStyle(words),
            lerp: FrostedEase.textStyle,
            builder: (context, drawn) => frostedText(
              context,
              item.label,
              drawn,
              textAlign: TextAlign.center,
              cap: true,
              snapped: true,
            ),
          ),
        );
        final side = s.side;
        final (edge, edges) = side == null
            ? (null, EdgeInsets.zero)
            : s.edgeOf(null, FrostedStrokes.regular);
        final least = s.minimumSize;
        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? FrostedChromeMetrics.segmentMinWidth,
            minHeight: height,
            maxHeight: height,
          ),
          // The chosen segment's face is the pill sliding under it.
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(plateRadius),
            shape: cutAt(i),
            color: s.fill,
            overlayColor: s.overlay,
            edge: edge,
            edges: edges,
            shadows: s.lift(const <BoxShadow>[]),
            padding:
                s.padding?.resolve(Directionality.of(context)) ??
                t.density.padding(
                  const EdgeInsets.symmetric(
                    horizontal: FrostedChromeMetrics.segmentInset,
                  ),
                ),
            child: word,
          ),
        );
      }

      // A mouse lays no light under a name.
      return FrostedOwnPointer(
        child: FrostedPressable(
          key: item.key,
          onPressed: onChanged == null ? null : () => onChanged!(item.value),
          semanticLabel: frostedPlainText(item.label),
          selected: on,
          radius: plateRadius,
          shape: cutAt(i),
          builder: (context, states, _) => draw(states),
        ),
      );
    }

    // .seg-ctl { display: inline-flex; padding: 3px; gap: 2px;
    //   border-radius: 999px; background: var(--wash) }
    // A strip of recessed glass, the chosen word on a brighter pill that
    // slides to the next choice.
    final chosen = segments.indexWhere((item) => item.value == value);
    // Each segment stands in its touch target (the floor, 40) round its
    // face, as Material pads a segmented button's: the strip is drawn as a
    // band behind the faces at their height and the inset round them, and
    // the targets reach past it above and below.
    const inset = FrostedChromeMetrics.segmentsInset;
    final reach =
        math.max(0.0, FrostedBreakpoints.hitTargetOf(context) - height) / 2;
    final pill = _Band(
      reach: reach,
      inset: inset,
      // In light mode the strip is a step deeper (an empty opening's), so the
      // glass lit under the choice reads against it; in dark mode the well's
      // own dark glass reads.
      band: FrostedGlass(
        material: FrostedMaterial.well,
        radius: BorderRadius.circular(height / 2 + inset),
        shape: band,
        color: frostedOpening(t, enabled: onChanged != null),
      ),
      child: FrostedSlidingPill(
        count: segments.length,
        selected: chosen < 0 ? null : chosen,
        inset: EdgeInsets.symmetric(vertical: reach),
        // The chosen word's pill: the strip's own glass lit under it,
        // level with it.
        // At an end of the strip it takes that end's corners, easing to
        // them as it slides there.
        pill: FrostedChosenPlate(
          radius: BorderRadius.circular(plateRadius),
          shape: chosen < 0 ? null : cutAt(chosen),
        ),
        // Use the same moving plate when the choices need several rows.
        builder: (context, keys) => _SegmentShares(
          fill: share,
          children: [
            for (final (i, item) in segments.indexed)
              KeyedSubtree(key: keys[i], child: segment(i, item)),
          ],
        ),
      ),
    );
    // A strip keeps its own height in a taller row and stands at the row's
    // centre, so its rim never grows away from the chosen plate; in a box
    // of any height it stays as tall as itself. It is as wide as its
    // segments, at the line's start (in a wrap or a row it takes only that
    // room), and a screen reader's box is the strip's; filled below 600 it
    // takes the width it is given.
    final group = Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: share ? null : 1,
      heightFactor: 1,
      child: Semantics(
        container: true,
        label: label,
        explicitChildNodes: true,
        child: FrostedDim(
          off: onChanged == null,
          // The words stand on the strip's glass: its ink where the page's
          // takes the backdrop's (FrostedPageForeground).
          child: FrostedOneChoice(
            child: FrostedPageForegroundScope.onFill(context, pill),
          ),
        ),
      ),
    );
    // Off, the label dims with the strip, once (FrostedDim).
    return labelled
        ? FrostedDim(
            off: onChanged == null,
            child: _Labelled(label, child: group),
          )
        : group;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<FrostedButtonSegment<T>>('segments', segments))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('label', label))
      ..add(FlagProperty('fill', value: fill, ifTrue: 'fill'))
      ..add(FlagProperty('labelled', value: labelled, ifTrue: 'labelled'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// The layout of the segments: each as wide as its label, or with [fill] all of
/// the same width. When a label would be cut off, the segments are below each
/// other.
class _SegmentShares extends MultiChildRenderObjectWidget {
  const _SegmentShares({required this.fill, required super.children});

  final bool fill;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSegmentShares(Directionality.of(context), fill);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSegmentShares renderObject,
  ) => renderObject
    ..direction = Directionality.of(context)
    ..fill = fill;
}

class _SharesData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegmentShares extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SharesData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SharesData>
    implements RawPaintsNothing {
  _RenderSegmentShares(this._direction, this._fill);

  static const double _gap = FrostedChromeMetrics.segmentsGap;

  bool _fill;
  set fill(bool value) {
    if (value == _fill) return;
    _fill = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SharesData) child.parentData = _SharesData();
  }

  double _gaps(int n) => _gap * math.max(0, n - 1);

  /// The widths of the segments, and whether they are below each other.
  ({List<double> widths, bool stacked}) _layoutFor(double width) {
    final own = [
      for (var c = firstChild; c != null; c = childAfter(c))
        c.getMaxIntrinsicWidth(double.infinity),
    ];
    if (own.isEmpty || !width.isFinite) return (widths: own, stacked: false);
    final room = math.max(0.0, width - _gaps(own.length));
    final total = own.fold(0.0, (a, b) => a + b);
    if (total > room + .01) {
      return (widths: List.filled(own.length, width), stacked: true);
    }
    // Filled, the segments share the room equally, as Material's segmented
    // button's do, while each label fits its share.
    if (_fill) {
      final even = room / own.length;
      if (own.every((w) => w <= even + .01)) {
        return (widths: List.filled(own.length, even), stacked: false);
      }
    }
    final extra = _fill ? (room - total) / own.length : 0.0;
    return (widths: [for (final w in own) w + extra], stacked: false);
  }

  double _extent(BoxConstraints bounds, List<double> widths, bool stacked) =>
      (_fill || stacked) && bounds.hasBoundedWidth
      ? bounds.maxWidth
      : widths.fold(0.0, (a, b) => a + b) + _gaps(widths.length);

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) {
    var sum = 0.0;
    var n = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      sum += c.getMaxIntrinsicWidth(height);
      n++;
    }
    return sum + _gaps(n);
  }

  double _tallest(double width, double Function(RenderBox, double) measure) {
    final (:widths, :stacked) = _layoutFor(width);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final cell = measure(c, widths[i++]);
      h = stacked ? h + cell : math.max(h, cell);
    }
    return stacked ? h + _gaps(widths.length) : h;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (:widths, :stacked) = _layoutFor(constraints.maxWidth);
    final h = _tallest(
      constraints.maxWidth,
      (c, w) => c.getDryLayout(BoxConstraints.tightFor(width: w)).height,
    );
    return constraints.constrain(
      Size(_extent(constraints, widths, stacked), h),
    );
  }

  @override
  void performLayout() {
    final (:widths, :stacked) = _layoutFor(constraints.maxWidth);
    final extent = _extent(constraints, widths, stacked);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      c.layout(
        BoxConstraints.tightFor(width: widths[i++]),
        parentUsesSize: true,
      );
      h = stacked ? h + c.size.height : math.max(h, c.size.height);
    }
    if (stacked) h += _gaps(widths.length);
    var offset = 0.0;
    i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final w = widths[i++];
      (c.parentData! as _SharesData).offset = stacked
          ? Offset(0, offset)
          : Offset(
              _direction == TextDirection.rtl ? extent - offset - w : offset,
              (h - c.size.height) / 2,
            );
      offset += (stacked ? c.size.height : w) + _gap;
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

// ---------------------------------------------------------------------------
// Switch
// ---------------------------------------------------------------------------

// The check printed in an on switch's room, at the look's track height.
const double _toggleCheck = 12;

/// A switch.
///
/// Your app keeps the [value]. With null as [onChanged] it is disabled, or with
/// [readOnly] it only shows the value.
///
/// The tap target is larger than the switch, and Enter and Space work too. A
/// screen reader reads [semanticLabel].
///
/// ```dart
/// FrostedSwitch(value: faceId, onChanged: (v) => setState(() => faceId = v), semanticLabel: 'Face ID')
/// ```
class FrostedSwitch extends StatelessWidget {
  /// A switch with a [value].
  const FrostedSwitch({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.readOnly = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(
         !readOnly || onChanged == null,
         'A read-only switch takes no onChanged.',
       );

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its name for a screen reader.
  final String semanticLabel;

  /// Whether it only shows its value. It isn't pale then, but can't be pressed,
  /// and [onChanged] has to be null.
  final bool readOnly;

  /// Its style, over [FrostedComponentThemes.switchTheme], also in the state
  /// `selected`.
  ///
  /// `foregroundColor` is the knob, `fixedSize` the size of the switch,
  /// `padding` the space round the knob, and `iconSize` the size of the check
  /// mark. The tap target stays at least 40.
  ///
  /// ```dart
  /// FrostedSwitch(
  ///   value: on,
  ///   onChanged: setOn,
  ///   semanticLabel: 'Face ID',
  ///   style: FrostedStyle(
  ///     backgroundColor: WidgetStateProperty.resolveWith(
  ///       (states) => states.contains(WidgetState.selected)
  ///           ? const Color(0xFF2F7D5B)
  ///           : null,
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor` and `textStyle`. Also uses `overlayColor`.
  final FrostedStyle? style;

  // Drawn at full strength: taking input, or reporting a setting.
  bool get _shown => onChanged != null || readOnly;

  FrostedStyleLayers _styleOf(FrostedThemeData t, {required bool on}) =>
      FrostedStyleLayers(style, t.components.switchTheme, {
        if (on) WidgetState.selected,
        if (!_shown) WidgetState.disabled,
      }, t);

  // The track at the style's size, else the look's (44 by 26) held within
  // the style's least and largest.
  static Size _sizeOf(FrostedStyleLayers s) {
    const look = Size(
      FrostedChromeMetrics.toggleWidth,
      FrostedChromeMetrics.toggleHeight,
    );
    return s.sizeConstraints?.constrain(look) ?? look;
  }

  @override
  Widget build(BuildContext context) {
    final size = _sizeOf(_styleOf(context.frostedTheme, on: value));
    return RawSwitchDrag(
      value: value,
      onChanged: onChanged,
      travel: size.width - size.height,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, RawSwitchThumb thumb) {
    final on = thumb.isOn;
    final t = context.frostedTheme;
    final live = onChanged != null;
    final shown = _shown;
    void flip() => onChanged?.call(!value);
    final motion = FrostedMotion.of(context);
    final duration = motion.fast;
    final s = _styleOf(t, on: on);
    final size = _sizeOf(s);
    final height = size.height;
    final direction = Directionality.of(context);
    // The room round the knob inside the track: 2 all round by default.
    final inset =
        s.paddingIn(direction) ??
        const EdgeInsets.all(FrostedChromeMetrics.toggleInset);
    final startInset = direction == TextDirection.ltr
        ? inset.left
        : inset.right;
    // A capsule round its knob unless a style cuts it to its own outline.
    final cut = s.cut(FrostedCorners.full, alwaysRound: true);
    final radius = FrostedStyleLayers.radiusOf(cut, height, height / 2);
    final fill = s.fill;
    final side = s.side;
    final (edge, edges) = side == null
        ? (s.edge, const EdgeInsets.all(FrostedStrokes.regular))
        : s.edgeOf(null, FrostedStrokes.regular);
    // An app's edge takes its own room inside the track (FrostedGlass): the
    // knob and the tint stand within it.
    final edged = edge == null ? 0.0 : edges.left;
    final knobSide = math.max(0.0, height - 2 * edged - inset.vertical);
    // A token theme in dark mode draws a dark knob (made for a light track); on
    // the dark glass track it would vanish, so it takes the ink there. A
    // light knob stands as it is.
    final knob =
        s.foreground ??
        (t.colorScheme.toggleKnob.computeLuminance() > .5
            ? t.colorScheme.toggleKnob
            : t.colorScheme.textPrimary);
    // The track is recessed glass, on or off. On, the knob stands at the end,
    // a check is printed in the room it left and the glass is tinted with the
    // act, so on reads at a glance and the track stays glass (light under
    // it, never filled); the knob is a disc of glass with the glass's own
    // light rim.
    // In dark mode on is the act's tint on the glass, strong enough to read as
    // on under a bright knob; in light mode the track holds it in ink (the main
    // act's fill, without its lift), its check in the act's light word. An
    // app's fill is what one sees: nothing lies over it, and its check is in
    // the words' ink, as a checkbox's is, where that reads on it.
    final dark = t.brightness == Brightness.dark;
    final onWash = t.colorScheme.accent.withValues(alpha: .4);
    final tinted = fill == null && s.overlay == null;
    final inked = tinted && !dark;
    final Color check;
    if (s.foreground case final own?) {
      check = own;
    } else if (fill != null) {
      check = frostedCheckOn(t, fill);
    } else {
      check = inked ? t.colorScheme.onButton : t.colorScheme.textPrimary;
    }
    final slide = Padding(
      padding: inset,
      child: AnimatedAlign(
        duration: thumb.isHeld ? Duration.zero : duration,
        curve: motion.curve,
        alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
        child: SizedBox.square(
          dimension: knobSide,
          // The knob's glass clears with the track's under a pointer (the
          // track's glass hands its surfaces none of its own clearing).
          child: Builder(
            builder: (context) => FrostedClearing(
              level: _KnobClearing.of(context),
              child: FrostedGlass(
                material: FrostedMaterial.pane,
                radius: BorderRadius.circular(knobSide / 2),
                shape: cut == null
                    ? null
                    : FrostedStyleLayers.around(cut, -inset.top - edged),
                // In dark mode an on knob is lit whole, a disc of light at the
                // track's end; off, and in light mode, it is the glass's milk.
                color: knob.withValues(alpha: knob.a * (dark && on ? 1 : .62)),
                ring: t.glass.rim,
                shadows: s.lift(t.shadows.toggleKnob),
              ),
            ),
          ),
        ),
      ),
    );
    final room = math.max(
      0.0,
      size.width - 2 * edged - knobSide - inset.horizontal,
    );
    // The act's tint lies on the glass inside the rim, so the lit hairline
    // round the track is the same on and off.
    const rim = FrostedChromeMetrics.outline;
    final tintShape =
        FrostedStyleLayers.around(cut, -edged - rim) ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            math.max(0, radius - edged - rim),
          ),
        );
    final tint = tinted
        ? Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(rim),
              child: AnimatedOpacity(
                opacity: on ? 1 : 0,
                duration: duration,
                curve: motion.curve,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: inked ? null : onWash,
                    gradient: inked ? t.colorScheme.buttonFill : null,
                    shape: tintShape,
                  ),
                  // Under the keyboard the ink grows a little lighter, as
                  // the main button does.
                  child: inked
                      ? Builder(
                          builder: (context) => FrostedFade(
                            opacity: _KnobClearing.keysOf(context) ? 1 : 0,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: frostedInkLight(t, 1),
                                shape: tintShape,
                              ),
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          )
        : null;
    final inside = Stack(
      fit: StackFit.expand,
      children: [
        ?tint,
        PositionedDirectional(
          start: startInset,
          top: 0,
          bottom: 0,
          width: room,
          child: AnimatedOpacity(
            opacity: on ? 1 : 0,
            duration: duration,
            curve: motion.curve,
            child: FrostedGlyph(
              RawGlyph.check,
              size:
                  s.iconSize ??
                  _toggleCheck * height / FrostedChromeMetrics.toggleHeight,
              color: check,
            ),
          ),
        ),
        slide,
      ],
    );
    FrostedGlass track(Widget inside) => fill != null || edge != null
        // A style's own fill or edge: drawn as it sets them.
        ? FrostedGlass(
            material: fill != null
                ? FrostedMaterial.paint
                : FrostedMaterial.well,
            radius: BorderRadius.circular(radius),
            shape: cut,
            color: fill,
            overlayColor: s.overlay,
            edge: edge,
            edges: edges,
            child: inside,
          )
        // The track is a recess in a field's language: a well a step deeper
        // than the glass it stands on, its rim the lit hairline in light mode
        // and the dark glass's rim in dark mode, never a dark line.
        : FrostedGlass(
            material: frostedOpeningMaterial(
              t,
              FrostedMaterial.well,
              enabled: shown,
            ),
            radius: BorderRadius.circular(radius),
            shape: cut,
            // Off, an empty opening: the well a step deeper in light mode.
            color: on ? null : frostedOpening(t, enabled: shown),
            overlayColor: s.overlay,
            ring: frostedLitEdge(t, t.controlEdge),
            child: inside,
          );
    Widget control = SizedBox.fromSize(
      size: size,
      child: _KeptInside(builder: track, child: inside),
    );
    control = FrostedDim(off: !shown, child: control);
    // The track stands in the target, laid out round it (as Material pads
    // a switch): the node, the press and the pointer span it; the focus ring
    // hugs the track. One that takes no press stands in the same target, so
    // turning it off moves nothing round it.
    return FrostedOwnSize(
      child: FrostedFocusHeard(
        builder: (context, focused) => Semantics(
          focused: live ? focused : null,

          container: true,
          label: semanticLabel,
          toggled: value,
          enabled: shown,
          readOnly: readOnly,
          focusable: live,
          onTap: live ? flip : null,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: live ? flip : null,
            child: FrostedPressArea(
              enabled: live,
              child: MouseRegion(
                cursor: live ? SystemMouseCursors.click : MouseCursor.defer,
                child: FrostedHitSlop(
                  // A bare one starts on its column's keyline.
                  alignment: AlignmentDirectional.centerStart,

                  child: FrostedKeyFocus(
                    focusNode: focusNode,
                    autofocus: autofocus,
                    enabled: live,
                    radius: radius,
                    keys: {
                      if (live) ...{
                        LogicalKeyboardKey.enter: flip,
                        LogicalKeyboardKey.space: flip,
                      },
                    },
                    // The pointer's clearing, read round the track, reaches
                    // the knob too; the keyboard's stays the track's own.
                    child: FrostedPressedSurface(
                      child: Builder(
                        builder: (context) => _KnobClearing(
                          level: switch (FrostedClearing.of(context)) {
                            final level when level < 1 => level,
                            _ => 0,
                          },
                          keys: FrostedClearing.litOf(context) >= 1,
                          child: control,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

// ---------------------------------------------------------------------------
// Month switch
// ---------------------------------------------------------------------------

// One of the month switch's arrows: a raised 32 round wearing its glyph, or,
// with nowhere to go, the glyph alone, faded and unspoken.

// ---------------------------------------------------------------------------
// Quick actions
// ---------------------------------------------------------------------------

/// An action of [FrostedQuickActions].
@immutable
class FrostedQuickAction {
  /// An action with an [icon] and a [label].
  const FrostedQuickAction(
    this.icon,
    this.label, {
    required this.onPressed,
    this.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its label.
  final Widget label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Its key.
  final Key? key;
}

/// A card with up to four actions side by side, each a round icon above its
/// label. A screen reader reads [semanticLabel] with the group.
///
/// ```dart
/// FrostedQuickActions([FrostedQuickAction(Icon(FrostedGlyphs.arrowLeftRight), Text('Transfer'), onPressed: transfer), FrostedQuickAction(Icon(FrostedGlyphs.receipt), Text('Pay a bill'), onPressed: bills), FrostedQuickAction(Icon(FrostedGlyphs.piggyBank), Text('Add to goal'), onPressed: goal), FrostedQuickAction(Icon(FrostedGlyphs.split), Text('Split'), onPressed: split)])
/// ```
class FrostedQuickActions extends StatelessWidget {
  /// A card with [actions].
  const FrostedQuickActions(
    this.actions, {
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The actions.
  final List<FrostedQuickAction> actions;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.actionTiles], for its surface, its
  /// size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.actionTiles],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final label =
        semanticLabel ?? FrostedLocalizations.of(context).quickActions;
    final t = context.frostedTheme;
    const round = FrostedChromeMetrics.actionRound;
    // .qa-b { gap: 8px; font: 500 12px/1.2 var(--font-t); color: var(--ink-2) }
    // .qa-b .ic { width: 44px; height: 44px; background: rgba(255,255,255,.8);
    //   box-shadow: var(--rim), var(--edge) }  .qa-b .ic .i { 18px }
    Widget action(FrostedQuickAction a) => FrostedPressable(
      key: a.key,
      onPressed: a.onPressed,
      semanticLabel: frostedPlainText(a.label),
      role: FrostedPressRole.link,
      radius: t.corner(RawCorner.medium, FrostedCorners.r12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedChromeMetrics.actionLabelGap,
        children: [
          SizedBox.square(
            dimension: round,
            child: FrostedGlass(
              material: FrostedMaterial.paint,
              radius: BorderRadius.circular(t.roundEnd(round / 2)),
              color: t.glass.fillHigh,
              sheen: t.glass.rim,
              shadows: [_edge(t)],
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: FrostedChromeMetrics.actionGlyph,
                    color: t.colorScheme.textPrimary,
                  ),
                  child: a.icon,
                ),
              ),
            ),
          ),
          frostedText(
            context,
            a.label,
            t.textTheme.labelMedium.line(14.4).c(t.colorScheme.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            softWrap: false,
          ),
        ],
      ),
    );
    // .qa { grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 4px;
    //   padding: 14px 8px }
    return _ownWidth(
      context,
      FrostedCard(
        padding: FrostedChromeMetrics.actionsInset,
        child: Semantics(
          container: true,
          label: label,
          explicitChildNodes: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: FrostedChromeMetrics.actionGap,
            children: [
              for (final a in actions)
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: _quickActionWide,
                    ),
                    child: action(a),
                  ),
                ),
            ],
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
      ..add(IterableProperty<FrostedQuickAction>('actions', actions))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Action tiles
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Quick amounts
// ---------------------------------------------------------------------------

/// Adds the dot of a selected choice in the top corner of [face], when it is
/// [on].
Widget _chosenDot(FrostedThemeData t, bool on, Widget face) => Stack(
  fit: StackFit.passthrough,
  children: [
    face,
    PositionedDirectional(
      top: 5,
      end: 5,
      child: ExcludeSemantics(
        child: FrostedFade(
          opacity: on ? 1 : 0,
          child: SizedBox.square(
            dimension: 7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.colorScheme.textPrimary,
              ),
            ),
          ),
        ),
      ),
    ),
  ],
);

// ---------------------------------------------------------------------------
// Icon picker
// ---------------------------------------------------------------------------

/// An icon of a [FrostedIconPicker].
@immutable
class FrostedIconChoice {
  /// An [icon] with its [label].
  const FrostedIconChoice(this.icon, this.label, {this.key});

  /// The icon.
  final Widget icon;

  /// Its name for a screen reader, which is also its value.
  final String label;

  /// Its key.
  final Key? key;
}

/// A grid of icons, of which one is selected. With [labelled] the [label] is
/// shown above it.
///
/// Your app keeps the [value], which is the label of an icon. With null as
/// [onChanged] it is disabled. A screen reader reads a group of radio buttons.
///
/// ```dart
/// FrostedIconPicker(icons: const [FrostedIconChoice(Icon(FrostedGlyphs.plane), 'Plane'), FrostedIconChoice(Icon(FrostedGlyphs.bike), 'Bike'), FrostedIconChoice(Icon(FrostedGlyphs.house), 'Home')], value: icon, onChanged: (v) => setState(() => icon = v))
/// ```
class FrostedIconPicker extends StatelessWidget {
  /// A grid of [icons].
  const FrostedIconPicker({
    required this.icons,
    required this.value,
    required this.onChanged,
    this.label,
    this.labelled = false,
    this.style,
    super.key,
  });

  /// The icons.
  final List<FrostedIconChoice> icons;

  /// The label of the selected icon; null for none.
  final String? value;

  /// Called with the label of the pressed icon; null disables it.
  final ValueChanged<String>? onChanged;

  /// Its name for a screen reader, shown above it with [labelled].
  final String? label;

  /// Whether [label] is shown above it.
  final bool labelled;

  /// Its style, over [FrostedComponentThemes.choiceGroup], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.choiceGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final label = this.label ?? FrostedLocalizations.of(context).icon;
    final t = context.frostedTheme;
    // .ico { height: 44px; border-radius: 12px; color: var(--ink-2);
    //   background: rgba(255,255,255,.82);
    //   box-shadow: inset 0 0 0 1px rgba(21,21,45,.08) }  .ico .i { 18px }
    // .ico.on { background: var(--ink-fill); color: #fff;
    //   box-shadow: var(--ink-lift) }
    Widget well(FrostedIconChoice choice) {
      final on = choice.label == value;
      return FrostedPressable(
        key: choice.key,
        onPressed: onChanged == null ? null : () => onChanged!(choice.label),
        semanticLabel: choice.label,
        selected: on,
        radius: t.corner(RawCorner.medium, FrostedChromeMetrics.iconWellRadius),
        child: SizedBox(
          height: FrostedChromeMetrics.iconWell,
          // Chosen, the well stays glass: a little clearer, its glyph in the
          // ink and a dot printed in its top corner, never a fill of ink.
          child: _chosenDot(
            t,
            on,
            FrostedGlass(
              material: FrostedMaterial.paint,
              radius: BorderRadius.circular(
                t.corner(RawCorner.medium, FrostedChromeMetrics.iconWellRadius),
              ),
              color: t.glass.well,
              overlayColor: on ? t.glass.tint : null,
              ring: frostedLitEdge(t, t.glass.wellEdge),
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: FrostedChromeMetrics.iconWellGlyph,
                    color: on
                        ? t.colorScheme.textPrimary
                        : t.colorScheme.textSecondary,
                  ),
                  child: choice.icon,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final group = _ownWidth(
      context,
      Semantics(
        container: true,
        label: label,
        explicitChildNodes: true,
        child: FrostedOneChoice(
          child: _Grid(
            columns: FrostedChromeMetrics.iconWellsPerRow,
            gap: FrostedChromeMetrics.iconWellGap,
            least: _iconWellWide,
            drawn: FrostedChromeMetrics.iconWell,
            children: [for (final choice in icons) well(choice)],
          ),
        ),
      ),
    );
    // Off, the label dims with the wells, once (FrostedDim).
    return labelled
        ? FrostedDim(
            off: onChanged == null,
            child: _Labelled(label, child: group),
          )
        : group;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedIconChoice>('icons', icons))
      ..add(StringProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('labelled', value: labelled, ifTrue: 'labelled'));
  }
}

/// Draws [band] behind [child], for controls whose tap targets are higher than
/// they look. The band is as high as the controls look, with [inset] round
/// them.
class _Band extends StatelessWidget {
  const _Band({
    required this.reach,
    required this.inset,
    required this.band,
    required this.child,
  });

  final double reach;
  final double inset;
  final Widget band;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final past = math.max(0.0, reach - inset);
    return Stack(
      children: [
        Positioned.fill(top: past, bottom: past, child: band),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: inset,
            vertical: math.max(0.0, inset - reach),
          ),
          child: child,
        ),
      ],
    );
  }
}

/// A grid of [columns] of the same width with a [gap] between them. Under
/// [_ownWidth] the cells are as wide as the widest, at least [least].
///
/// Cells that are lower than their tap targets ([drawn]) still have the same
/// gap. When there is little space the gaps become smaller first, down to 4,
/// and then there are fewer columns.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.columns,
    required this.gap,
    required this.children,
    this.least = 0,
    this.drawn,
  });

  final int columns;
  final double gap;
  final List<Widget> children;
  final double least;
  final double? drawn;

  @override
  Widget build(BuildContext context) {
    final target = FrostedBreakpoints.hitTargetOf(context);
    return _Cells(
      columns: columns,
      gap: gap,
      rowGap: switch (drawn) {
        final drawn? => math.max(0.0, gap - math.max(0.0, target - drawn)),
        null => gap,
      },
      least: least,
      floor: target,
      textDirection: Directionality.of(context),
      children: [
        ...children,
        // The last row's empty cells, which keep their width.
        for (var i = children.length; i % columns != 0; i++)
          const SizedBox.shrink(),
      ],
    );
  }
}

/// The layout of a [_Grid]: at most [columns] in a row, none narrower than
/// [floor], with [gap] between them and [rowGap] between the rows.
class _Cells extends MultiChildRenderObjectWidget {
  const _Cells({
    required this.columns,
    required this.gap,
    required this.rowGap,
    required this.least,
    required this.floor,
    required this.textDirection,
    required super.children,
  });

  final int columns;
  final double gap;
  final double rowGap;
  final double least;
  final double floor;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCells(columns, gap, rowGap, least, floor, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderCells renderObject) {
    renderObject
      ..columns = columns
      ..gap = gap
      ..rowGap = rowGap
      ..least = least
      ..floor = floor
      ..textDirection = textDirection;
  }
}

class _CellData extends ContainerBoxParentData<RenderBox> {}

class _RenderCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellData>
    implements RawPaintsNothing {
  _RenderCells(
    this._columns,
    this._gap,
    this._rowGap,
    this._least,
    this._floor,
    this._textDirection,
  );

  int get columns => _columns;
  int _columns;
  set columns(int value) {
    if (value == _columns) return;
    _columns = value;
    markNeedsLayout();
  }

  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double get rowGap => _rowGap;
  double _rowGap;
  set rowGap(double value) {
    if (value == _rowGap) return;
    _rowGap = value;
    markNeedsLayout();
  }

  double get least => _least;
  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  double get floor => _floor;
  double _floor;
  set floor(double value) {
    if (value == _floor) return;
    _floor = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellData) child.parentData = _CellData();
  }

  /// The number of columns, the gap and the width of a cell at [width].
  (int, double, double) _fit(double width) {
    final closest = math.min(_gap, FrostedSpacing.s4);
    var n = math.max(1, _columns);
    while (n > 1 && n * _floor + (n - 1) * closest > width) {
      n--;
    }
    final g = n < 2
        ? 0.0
        : math.min(_gap, math.max(closest, (width - n * _floor) / (n - 1)));
    return (n, g, math.max(0.0, (width - (n - 1) * g) / n));
  }

  List<RenderBox> get _cells => [
    for (var c = firstChild; c != null; c = childAfter(c)) c,
  ];

  double _across(double Function(RenderBox child) widthOf) {
    var widest = _least;
    for (final c in _cells) {
      widest = math.max(widest, widthOf(c));
    }
    return widest * _columns + _gap * (_columns - 1);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _across((c) => c.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _across((c) => c.getMaxIntrinsicWidth(double.infinity));

  double _down(double width, double Function(RenderBox, double) heightOf) {
    final (n, _, cell) = _fit(width);
    final cells = _cells;
    var total = 0.0;
    for (var row = 0; row < cells.length; row += n) {
      var tallest = 0.0;
      for (var i = row; i < math.min(row + n, cells.length); i++) {
        tallest = math.max(tallest, heightOf(cells[i], cell));
      }
      total += tallest + (row == 0 ? 0 : _rowGap);
    }
    return total;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _down(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _down(width, (c, w) => c.getMaxIntrinsicHeight(w));

  double _widthIn(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth
      : constraints.constrainWidth(computeMaxIntrinsicWidth(double.infinity));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final width = _widthIn(constraints);
    return constraints.constrain(
      Size(
        width,
        _down(
          width,
          (c, w) => c.getDryLayout(BoxConstraints.tightFor(width: w)).height,
        ),
      ),
    );
  }

  @override
  void performLayout() {
    final width = _widthIn(constraints);
    final (n, g, cell) = _fit(width);
    final cells = _cells;
    var y = 0.0;
    for (var row = 0; row < cells.length; row += n) {
      if (row > 0) y += _rowGap;
      var tallest = 0.0;
      for (var i = row; i < math.min(row + n, cells.length); i++) {
        final child = cells[i]
          ..layout(BoxConstraints.tightFor(width: cell), parentUsesSize: true);
        tallest = math.max(tallest, child.size.height);
        final column = i - row;
        final x = _textDirection == TextDirection.rtl
            ? width - cell - column * (cell + g)
            : column * (cell + g);
        (child.parentData! as _CellData).offset = Offset(x, y);
      }
      y += tallest;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// Keeps the state of [child] when its surface changes from glass to a plain
/// colour and back, so that a knob goes on moving.
class _KeptInside extends StatefulWidget {
  const _KeptInside({required this.builder, required this.child});

  final Widget Function(Widget child) builder;
  final Widget child;

  @override
  State<_KeptInside> createState() => _KeptInsideState();
}

class _KeptInsideState extends State<_KeptInside> {
  final _inside = GlobalKey();

  @override
  Widget build(BuildContext context) =>
      widget.builder(KeyedSubtree(key: _inside, child: widget.child));
}

// How far a switch's knob clears: the pointer's clearing round its track;
// and whether the keyboard holds the switch, for the ink on its track.
class _KnobClearing extends InheritedWidget {
  const _KnobClearing({
    required this.level,
    required this.keys,
    required super.child,
  });

  final double level;
  final bool keys;

  static bool keysOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_KnobClearing>()?.keys ??
      false;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_KnobClearing>()?.level ?? 0;

  @override
  bool updateShouldNotify(_KnobClearing old) =>
      old.level != level || old.keys != keys;
}
