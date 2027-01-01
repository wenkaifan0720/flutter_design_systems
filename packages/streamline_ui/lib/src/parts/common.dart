// Helpers the parts share. Internal.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/fonts.dart';
import 'card.dart' show StreamlineCard;
import '../theme/merge.dart';
import '../theme/theme.dart';

/// Marks a surface, as a card, a dialog or a bar, on which components stand in
/// recesses instead of chrome edges of their own.
///
/// Streamline's own surfaces have one. Put one round the content of a surface
/// of your own, so that components stand on it as on a [StreamlineCard]:
///
/// ```dart
/// DecoratedBox(
///   decoration: BoxDecoration(color: StreamlineTheme.of(context).colors.enamel),
///   child: StreamlineSeat(child: StreamlineSlider(value: 0.4, onChanged: (_) {})),
/// )
/// ```
///
/// [maybeOf] reads it, and is null on the page. A component can choose
/// otherwise ([StreamlineMerge], [StreamlineMergeScope],
/// [StreamlineThemeData.merges]).
///
/// {@category Theme}
class StreamlineSeat extends InheritedWidget {
  /// Puts the components in [child] into recesses, or with [seated] false gives
  /// them chrome edges again.
  const StreamlineSeat({super.key, this.seated = true, required super.child});

  /// Whether the components below stand in recesses. False gives them chrome
  /// edges again, as on a page inside a card.
  final bool seated;

  /// The nearest [StreamlineSeat] above [context], or null on the page.
  ///
  /// ```dart
  /// final onEnamel = StreamlineSeat.maybeOf(context)?.seated ?? false;
  /// ```
  static StreamlineSeat? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StreamlineSeat>();

  @override
  bool updateShouldNotify(StreamlineSeat oldWidget) =>
      seated != oldWidget.seated;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('seated', value: seated, ifFalse: 'bezels', ifTrue: 'seats'),
    );
  }
}

/// Whether [context] is on a card, a dialog or a bar.
bool streamlineOnEnamel(BuildContext context) =>
    StreamlineSeat.maybeOf(context)?.seated ?? false;

/// Whether a component of [kind] at [context] stands in a recess: on a card, a
/// dialog or a bar, unless it chooses otherwise ([StreamlineMerge]).
bool streamlineSeated(BuildContext context, Type kind) =>
    streamlineOnEnamel(context) &&
    StreamlineMerge.resolve(context, kind: kind) == StreamlineMerge.merge;

/// Marks the content of a toolbar. In one the buttons of a toggle group are as
/// wide as their own labels, so that more fit.
class InToolbar extends InheritedWidget {
  /// Marks [child] as a toolbar's content.
  const InToolbar({super.key, required super.child});

  /// Whether [context] is in a toolbar.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InToolbar>() != null;

  @override
  bool updateShouldNotify(InToolbar oldWidget) => false;
}

/// A plate that [animation] opens and closes: it slides to its place from
/// [from], a part of its size away. It fades only when it leaves, as a dialog
/// does. With Reduce Motion it doesn't slide.
class SlidingPlate extends StatelessWidget {
  /// [child], opened by [animation].
  const SlidingPlate({
    super.key,
    required this.animation,
    required this.from,
    required this.child,
  });

  /// How far it is open, from 0 to 1.
  final Animation<double> animation;

  /// Where it comes from, as a fraction of its size.
  final Offset from;

  /// The plate.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) => Opacity(
      opacity: animation.status == AnimationStatus.reverse
          ? animation.value.clamp(0, 1)
          : 1,
      child: child,
    ),
    child: rawReduceMotionOf(context)
        ? child
        : SlideTransition(
            position: animation.drive(Tween(begin: from, end: Offset.zero)),
            child: child,
          ),
  );
}

/// An empty space.
class Gap extends StatelessWidget {
  /// A space of [size] in both directions.
  const Gap(this.size, {super.key});

  /// The width and height.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}

/// An icon on a component of a fixed size. It grows from [size] with the user's
/// text size, up to [most].
class KeyIcon extends StatelessWidget {
  /// Shows [child] with [size] and [color].
  const KeyIcon({
    super.key,
    required this.size,
    required this.most,
    required this.color,
    required this.child,
  });

  /// The size at the normal text size.
  final double size;

  /// The largest size.
  final double most;

  /// The colour.
  final Color color;

  /// The icon, usually a [StreamlineIcon].
  final Widget child;

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(
      color: color,
      size: math.min(most, MediaQuery.textScalerOf(context).scale(size)),
      applyTextScaling: false,
    ),
    child: child,
  );
}

/// [time] with a normal space before its AM or PM, since the narrow one is too
/// narrow in Jost.
String spacedTime(String time) => time.replaceAll('\u{202F}', '\u{A0}');

/// The text of [child] when it is a plain [Text], else null.
String? wordsOf(Widget? child) => child is Text
    ? (child.data ?? child.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// Tells a component inside a label, whose text changes, how the label is set.
class LegendScope extends InheritedWidget {
  /// Marks the text in [child] as a label.
  const LegendScope({
    super.key,
    required this.caps,
    required this.maxLines,
    required super.child,
  });

  /// Whether it is in capitals.
  final bool caps;

  /// The most lines it takes.
  final int maxLines;

  /// [piece] as a label ([legendOf]) when it stands in one.
  static Widget piece(BuildContext context, Widget piece) {
    final legend = context.dependOnInheritedWidgetOfExactType<LegendScope>();
    return legend == null || wordsOf(piece) == null
        ? piece
        : legendOf(
            context,
            piece,
            DefaultTextStyle.of(context).style,
            caps: legend.caps,
            maxLines: legend.maxLines,
          );
  }

  @override
  bool updateShouldNotify(LegendScope old) =>
      old.caps != caps || old.maxLines != maxLines;
}

/// [child] as a button's label in [style]: in capitals where the theme and the
/// language have them, centred, on at most [maxLines] lines. A widget other
/// than a plain [Text] is shown as it is, but text that changes in it
/// (`StreamlineSwap`) is a label too.
Widget legendOf(
  BuildContext context,
  Widget child,
  TextStyle style, {
  bool caps = true,
  int maxLines = 1,
  TextAlign? textAlign,
}) {
  final words = wordsOf(child);
  if (words == null || child is! Text) {
    return DefaultTextStyle.merge(
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      softWrap: maxLines > 1,
      textAlign: textAlign ?? (maxLines > 1 ? TextAlign.center : null),
      child: LegendScope(caps: caps, maxLines: maxLines, child: child),
    );
  }
  final theme = StreamlineTheme.of(context);
  final shown = caps
      ? theme.textTheme.caps(words, Localizations.maybeLocaleOf(context))
      : words;
  final text = Text(
    shown,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    softWrap: maxLines > 1,
    textAlign:
        textAlign ??
        child.textAlign ??
        (maxLines > 1 ? TextAlign.center : null),
    // On two lines it is as wide as the longer, so an icon stays beside it.
    textWidthBasis: maxLines > 1 ? TextWidthBasis.longestLine : null,
    semanticsLabel: child.semanticsLabel ?? (shown == words ? null : words),
    style: streamlineScriptStyle(style.merge(child.style), shown),
  );
  return _Snug(
    wraps: maxLines > 1,
    child: RawWholeLetters(child: text),
  );
}

/// The height of a component at the normal text size: its style's
/// `minimumSize`, else [base] with the theme's density.
double heightOf(BuildContext context, RawStyleOf look, double base) =>
    look.minimumSize?.height ??
    StreamlineTheme.of(context).density.height(base, least: 24);

/// The mouse cursor from the style [layers]; null, for the platform's, when
/// none gives one.
WidgetStateMouseCursor? cursorOf(List<RawStyle?> layers) =>
    layers.every((layer) => layer?.mouseCursor == null)
    ? null
    : WidgetStateMouseCursor.resolveWith(
        (states) =>
            RawStyleOf(layers, states).mouseCursor ??
            WidgetStateMouseCursor.clickable.resolve(states),
      );

/// The corner radius of a button of [height]: half its height, up to 30.
double keyCorner(double height) => math.min(height / 2, 30);

/// The space above and below a button's label, together.
const double legendRoom = 16;

/// The least height of a field with one line. It is the same for every field,
/// so that they line up.
const double fieldHeight = 50;

/// The space above and below the text of a field with one line, at the standard
/// density.
const double fieldAir = 12;

/// [air] with the theme's density.
double airOf(StreamlineThemeData theme, [double air = fieldAir]) => math.max(
  0,
  air - (fieldHeight - theme.density.height(fieldHeight, least: 24)) / 2,
);

/// The height of a menu's row, for a finger.
const double menuRowHeight = 44;

/// The height of a menu's row at [context]: [menuRowHeight], or that of the device that the theme names. [of] is the
/// height of another row.
double menuRowHeightOf(BuildContext context, [double of = menuRowHeight]) {
  final theme = StreamlineTheme.of(context);
  return theme.device == null ? of : theme.density.height(of, least: 24);
}

/// The height of the tallest of [labels] in [style] and [width], on one or two
/// lines.
double legendHeight(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double width,
) {
  final scaler = MediaQuery.textScalerOf(context);
  var h = 0.0;
  for (final l in labels) {
    final p = TextPainter(
      text: TextSpan(text: l, style: streamlineScriptStyle(style, l)),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: math.max(0, width + 1));
    h = math.max(h, p.height);
    p.dispose();
  }
  return h;
}

/// The least size of a label, in pixels.
const double _leastPixels = 10;
const double _leastLegend = 0.5;

/// The scale at which [text] fits [room] on two lines without breaking or
/// cutting a word, and the width at which the two lines are closest in length.
({double size, double width}) _wholeAt(
  InlineSpan text,
  TextDirection direction,
  TextScaler scaler,
  double room,
) {
  final p = TextPainter(
    text: text,
    textDirection: direction,
    textScaler: scaler,
    maxLines: 2,
  )..layout();
  final size = scaler.scale(text.style?.fontSize ?? _leastPixels);
  final least = (_leastPixels / size).clamp(_leastLegend, 1.0);
  // The narrowest the words go is their longest word.
  var k = (room / math.max(1, p.minIntrinsicWidth)).clamp(least, 1.0);
  p.layout(maxWidth: room / k);
  while (p.didExceedMaxLines && k > least) {
    k = math.max(least, k - 0.03);
    p.layout(maxWidth: room / k);
  }
  // The narrowest that still holds it all, to half a pixel.
  var wide = room / k;
  if (!p.didExceedMaxLines && p.computeLineMetrics().length > 1) {
    var narrow = math.max(wide / 2, p.minIntrinsicWidth);
    while (wide - narrow > 0.5) {
      final w = (wide + narrow) / 2;
      p.layout(maxWidth: w);
      p.didExceedMaxLines ? narrow = w : wide = w;
    }
  }
  p.dispose();
  return (size: k, width: wide);
}

/// [style] at [scale] of its size and letter spacing.
TextStyle legendAt(TextStyle style, double scale) => style.copyWith(
  fontSize: style.fontSize! * scale,
  letterSpacing: (style.letterSpacing ?? 0) * scale,
);

/// The scale at which every one of [labels] fits [width].
double legendScale(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double width,
) => labels.fold(
  1,
  (k, l) => math.min(
    k,
    _wholeAt(
      TextSpan(text: l, style: streamlineScriptStyle(style, l)),
      Directionality.of(context),
      MediaQuery.textScalerOf(context),
      math.max(1, width),
    ).size,
  ),
);

/// Lets a label be up to a pixel wider than its space, so that rounding never
/// cuts its last letter. One that [wraps] gets smaller when two lines can't
/// hold it.
class _Snug extends SingleChildRenderObjectWidget {
  const _Snug({required this.wraps, required super.child});

  final bool wraps;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSnug(wraps);

  @override
  void updateRenderObject(BuildContext context, _RenderSnug renderObject) =>
      renderObject.wraps = wraps;
}

class _RenderSnug extends RenderShiftedBox {
  _RenderSnug(this._wraps) : super(null);

  bool _wraps;
  set wraps(bool v) {
    if (v == _wraps) return;
    _wraps = v;
    markNeedsLayout();
  }

  // The size the legend is set at.
  double _scale = 1;

  (BoxConstraints, double) _give(RenderBox child, BoxConstraints c) {
    if (!c.maxWidth.isFinite) return (c, 1);
    final room = c.maxWidth + 1;
    var k = 1.0;
    var width = room;
    // The words, inside what a screen reader hears them as.
    RenderBox? words = child;
    while (words is RenderProxyBox) {
      words = words.child;
    }
    if (_wraps && words is RenderParagraph) {
      final at = _wholeAt(
        words.text,
        words.textDirection,
        words.textScaler,
        room,
      );
      k = at.size;
      width = at.width;
    }
    return (
      BoxConstraints(
        minWidth: math.min(c.minWidth / k, width),
        maxWidth: width,
        minHeight: c.minHeight / k,
        maxHeight: c.maxHeight / k,
      ),
      k,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    final (given, k) = _give(c, constraints);
    return constraints.constrain(c.getDryLayout(given) * k);
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    final (given, k) = _give(c, constraints);
    _scale = k;
    c.layout(given, parentUsesSize: true);
    final set = c.size * k;
    size = constraints.constrain(set);
    (c.parentData! as BoxParentData).offset = Offset(
      (size.width - set.width) / 2,
      (size.height - set.height) / 2,
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final c = child;
    final d = c?.getDistanceToActualBaseline(baseline);
    if (c == null || d == null) return null;
    return d * _scale + (c.parentData! as BoxParentData).offset.dy;
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    super.applyPaintTransform(child, transform);
    transform.scaleByDouble(_scale, _scale, 1, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    final offset = (c.parentData! as BoxParentData).offset;
    return result.addWithPaintTransform(
      transform: Matrix4.translationValues(offset.dx, offset.dy, 0)
        ..scaleByDouble(_scale, _scale, 1, 1),
      position: position,
      hitTest: (result, position) => c.hitTest(result, position: position),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final c = child!;
    layer = context.pushTransform(
      needsCompositing,
      offset + (c.parentData! as BoxParentData).offset,
      Matrix4.diagonal3Values(_scale, _scale, 1),
      (context, offset) => context.paintChild(c, offset),
      oldLayer: layer as TransformLayer?,
    );
  }
}

/// The width of the widest of [labels] in [style], plus [extra].
double widestLabel(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double extra,
) => labelWidths(context, labels, style, extra).fold(extra, math.max);

/// The width of each of [labels] in [style] on one line, plus [extra].
List<double> labelWidths(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double extra,
) {
  final scaler = MediaQuery.textScalerOf(context);
  return [
    for (final l in labels)
      () {
        final p = TextPainter(
          text: TextSpan(text: l, style: streamlineScriptStyle(style, l)),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final w = p.width;
        p.dispose();
        return w + extra;
      }(),
  ];
}
