// Helpers the parts share. Internal.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWholeLetters;

import '../theme/fonts.dart';
import 'card.dart' show StreamlineCard;
import '../theme/merge.dart';
import '../theme/theme.dart';

/// A chrome-framed surface (a card, a dialog, a bar): the parts on it are set
/// into its enamel, in seats, not each in a bezel of its own.
///
/// Read it with [maybeOf]: null on the page. An app's own container publishes
/// itself with one round its content, so the parts inside sit in seats as on
/// a [StreamlineCard]:
///
/// ```dart
/// DecoratedBox(
///   decoration: BoxDecoration(color: StreamlineTheme.of(context).colors.enamel),
///   child: StreamlineSeat(child: StreamlineSlider(value: 0.4, onChanged: (_) {})),
/// )
/// ```
///
/// A part chooses whether to sit in a seat ([StreamlineMerge],
/// [StreamlineMergeScope], [StreamlineThemeData.merges]).
///
/// {@category Theme}
class StreamlineSeat extends InheritedWidget {
  /// Seats the parts in [child] ([seated]) or gives them bezels again.
  const StreamlineSeat({super.key, this.seated = true, required super.child});

  /// Whether parts below sit in seats. False restores bezels below a seat
  /// (a page inside a card).
  final bool seated;

  /// The seated surface round [context], or null on the page.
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

/// Whether [context] stands on a seated surface's enamel: what ink is read on,
/// whatever its parts choose.
bool streamlineOnEnamel(BuildContext context) =>
    StreamlineSeat.maybeOf(context)?.seated ?? false;

/// Whether a part of [kind] at [context] sits in a seat: on a seated surface,
/// unless it stands separate ([StreamlineMerge]).
bool streamlineSeated(BuildContext context, Type kind) =>
    streamlineOnEnamel(context) &&
    StreamlineMerge.resolve(context, kind: kind) == StreamlineMerge.merge;

/// Marks the keys of a toolbar: a bank of toggles in one has keys as wide
/// as their own words, so more of the bar fits before any folds away.
class InToolbar extends InheritedWidget {
  /// Marks [child] as a toolbar's.
  const InToolbar({super.key, required super.child});

  /// Whether [context] is in a toolbar.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InToolbar>() != null;

  @override
  bool updateShouldNotify(InToolbar oldWidget) => false;
}

/// A horizontal or vertical gap.
class Gap extends StatelessWidget {
  /// A gap of [size] both ways.
  const Gap(this.size, {super.key});

  /// Its width and height.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}

/// An icon on a key or a plate of a fixed size: it grows from [size] with the
/// reader's text as far as the face holds it, to [most], and no further.
class KeyIcon extends StatelessWidget {
  /// [child] at [size], in [color].
  const KeyIcon({
    super.key,
    required this.size,
    required this.most,
    required this.color,
    required this.child,
  });

  /// Its size at the text's own.
  final double size;

  /// Its largest.
  final double most;

  /// Its colour.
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

/// [time] with a full space before its AM or PM: Jost's narrow one runs them
/// together.
String spacedTime(String time) => time.replaceAll('\u{202F}', '\u{A0}');

/// The words of [child] when it is plain [Text].
String? wordsOf(Widget? child) => child is Text
    ? (child.data ?? child.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// [child] as a key's legend: in capitals where the language has them and
/// the theme prints them, in [style] fitted to the script, on [maxLines]
/// lines at most, centred. Any widget other than plain [Text] is shown in
/// [style] as it is.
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
      child: child,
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

/// The corners of a key [height] tall: round ends, until a second line makes
/// it taller than any capsule.
double keyCorner(double height) => math.min(height / 2, 30);

/// What a key keeps clear over and under its legend, together.
const double legendRoom = 16;

/// The least height of a field's window of one line, the same for every
/// field: they stand in one row, and one that gains a key (a search's clear)
/// keeps its height.
const double fieldHeight = 50;

/// The room over and under a field's one line of words.
const double fieldAir = 12;

/// A menu row's height: every list of choices on a plate is made of them.
const double menuRowHeight = 44;

/// How tall the tallest of [labels] stands in [style] in [width]: on one
/// line, or where that is too narrow on two.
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

/// The least size a legend is set at, in pixels, and the least of its own.
const double _leastPixels = 10;
const double _leastLegend = 0.5;

/// The size, of 1, at which [text] stands whole on two lines in [room], no
/// word broken and nothing cut; and the width, at its own size, in which the
/// two are nearest as long, so no letter or short word stands alone.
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

/// [style] set at [scale] of its size, its tracking with it.
TextStyle legendAt(TextStyle style, double scale) => style.copyWith(
  fontSize: style.fontSize! * scale,
  letterSpacing: (style.letterSpacing ?? 0) * scale,
);

/// The size, of 1, at which each of [labels] stands whole in [width].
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

/// Lets a legend run up to a pixel past the width it is given, into its
/// key's padding, rather than fade or wrap: a parent that gives a key a
/// fraction of a pixel less than it asked for (rounding a row into halves)
/// never cuts its last letter. One that [wraps] is set smaller where two lines
/// do not hold it, so no word breaks or is cut.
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

/// The width the widest of [labels] needs in [style] at the current text
/// scale, plus [extra].
double widestLabel(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double extra,
) => labelWidths(context, labels, style, extra).fold(extra, math.max);

/// The width each of [labels] takes set in [style] on one line, plus
/// [extra].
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
