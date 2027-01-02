/// What a shape is made of: a text, or whatever a widget shows. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'flow.dart';
import 'picture.dart';

/// Something that is drawn, and its parts, each of which can become a part of
/// something else.
abstract class ShapeContent {
  /// How large it is.
  Size get size;

  /// The size that its figures and its edges go by: of a text its font size.
  double get em;

  /// About how wide its strokes are.
  double get stroke;

  /// How far down its first baseline is.
  double get base => 0;

  /// What its parts are called, for finding which becomes which.
  List<String> get parts;

  /// Whether it flows into another where nobody says how it changes. A word whose
  /// letters join can't be read on its way to another, nor can a page of text.
  bool get flows;

  /// Whether it is too long to match its parts one by one.
  bool get fadesAsOne => false;

  /// Where each part is.
  List<Rect> get rooms;

  /// The figure of each part in its place, from the line at [anchor] of the width.
  Future<List<Placed>> figures(double anchor, Object owner);

  /// Draws it, or only those of its parts that are in [only], in white.
  void paint(Canvas canvas, [Set<int>? only]);

  /// Whether a part of it looks as the same part of [other] does.
  bool isAlike(ShapeContent other);

  /// Lets go of what it holds.
  void dispose();

  /// The parts of each line that are seen, from left to right.
  late final List<List<int>> lines = () {
    final found = <List<int>>[];
    Rect? last;
    for (var i = 0; i < parts.length; i++) {
      final room = rooms[i];
      if (room.isEmpty || parts[i].trim().isEmpty) continue;
      if (last == null ||
          (room.center.dy - last.center.dy).abs() > last.height / 2) {
        found.add([]);
        last = room;
      }
      found.last.add(i);
    }
    for (final line in found) {
      line.sort((a, b) => rooms[a].left.compareTo(rooms[b].left));
    }
    return found;
  }();

  /// The parts in two groups, or four where it has several lines. None touches
  /// another of its group: blurred together, each has nothing of the other's blur.
  late final List<Set<int>> groups = [
    for (var n = 0; n < (lines.length > 1 ? 4 : 2); n++)
      {
        for (final (l, line) in lines.indexed)
          if (l % 2 == n ~/ 2)
            for (final (k, i) in line.indexed)
              if (k % 2 == n % 2) i,
      },
  ].where((group) => group.isNotEmpty).toList();

  /// Where a part is alone in the picture of its group: half of the way to the
  /// next ones in it.
  Rect aloneOf(int part) {
    const far = 1e5;
    final l = lines.indexWhere((line) => line.contains(part));
    final line = lines[l], k = line.indexOf(part), room = rooms[part];
    double top(List<int> line) =>
        line.map((i) => rooms[i].top).reduce(math.min);
    double foot(List<int> line) =>
        line.map((i) => rooms[i].bottom).reduce(math.max);
    return Rect.fromLTRB(
      k < 2 ? -far : (rooms[line[k - 2]].right + room.left) / 2,
      l < 2 ? -far : (foot(lines[l - 2]) + top(line)) / 2,
      k + 2 < line.length ? (room.right + rooms[line[k + 2]].left) / 2 : far,
      l + 2 < lines.length ? (foot(line) + top(lines[l + 2])) / 2 : far,
    );
  }
}

/// A text, laid out.
class TextContent extends ShapeContent {
  /// Lays it out as [TextPainter] does.
  TextContent(
    this.text, {
    required TextStyle style,
    required this.direction,
    this.align = TextAlign.start,
    this.scaler = TextScaler.noScaling,
    this.maxLines,
    this.ellipsis,
    this.locale,
    this.widthBasis = TextWidthBasis.parent,
    this.heightBehavior,
    this.minWidth = 0,
    this.maxWidth = double.infinity,
  }) : style = TextFigures.mask(style) {
    _painter = _laid(TextSpan(text: text, style: this.style));
  }

  /// The text.
  final String text;

  /// Its style, in white and with nothing but the letters themselves.
  final TextStyle style;

  /// As on a [TextPainter].
  final TextDirection direction;

  /// As on a [TextPainter].
  final TextAlign align;

  /// As on a [TextPainter].
  final TextScaler scaler;

  /// As on a [TextPainter].
  final int? maxLines;

  /// As on a [TextPainter].
  final String? ellipsis;

  /// As on a [TextPainter].
  final Locale? locale;

  /// As on a [TextPainter].
  final TextWidthBasis widthBasis;

  /// As on a [TextPainter].
  final TextHeightBehavior? heightBehavior;

  /// The room it is laid out in.
  final double minWidth, maxWidth;

  late final TextPainter _painter;

  // Some of its parts, each in its place among the others. Those asked for last.
  final _some = <(Set<int>, TextPainter)>[];

  TextPainter _laid(TextSpan span) => TextPainter(
    text: span,
    textAlign: align,
    textDirection: direction,
    textScaler: scaler,
    maxLines: maxLines,
    ellipsis: ellipsis,
    locale: locale,
    textWidthBasis: widthBasis,
    textHeightBehavior: heightBehavior,
  )..layout(minWidth: minWidth, maxWidth: maxWidth);

  /// Whether [other] is the same text in the same place.
  bool isSame(TextContent other) =>
      isSameText(other) &&
      other.align == align &&
      other.maxLines == maxLines &&
      other.ellipsis == ellipsis &&
      other.widthBasis == widthBasis &&
      other.heightBehavior == heightBehavior &&
      (other.minWidth == minWidth && other.maxWidth == maxWidth ||
          other.size == size && lines.length < 2 && other.lines.length < 2);

  /// Whether [other] is the same text, wherever it is.
  bool isSameText(TextContent other) => other.text == text && isAlike(other);

  @override
  bool isAlike(ShapeContent other) =>
      other is TextContent &&
      other.style == style &&
      other.scaler == scaler &&
      other.direction == direction &&
      other.locale == locale;

  @override
  late final Size size = _painter.size;

  @override
  late final double em = scaler.scale(style.fontSize ?? 14);

  // Of the weights of common typefaces.
  @override
  late final double stroke = () {
    final own = style.fontVariations?.where((one) => one.axis == 'wght');
    final weight = own == null || own.isEmpty
        ? (style.fontWeight ?? FontWeight.normal).value
        : own.first.value;
    return em * (.028 + .00016 * weight);
  }();

  @override
  late final double base = baseOf(_painter);

  /// How far down the first line's [baseline] is.
  double baselineOf(TextBaseline baseline) =>
      _painter.computeDistanceToActualBaseline(baseline);

  /// How narrow and how wide it can be.
  ({double least, double most}) get widths =>
      (least: _painter.minIntrinsicWidth, most: _painter.maxIntrinsicWidth);

  // What is cut off with a sign for it goes as one.
  late final bool _isCut = ellipsis != null && _painter.didExceedMaxLines;

  // What lies beyond the last line has no place to move from.
  late final String _visible = () {
    if (_isCut || !_painter.didExceedMaxLines) return text;
    final line = _painter.computeLineMetrics().lastOrNull;
    if (line == null) return '';
    final at = _painter.getPositionForOffset(
      Offset(line.left + line.width / 2, line.baseline),
    );
    final end = _painter.getLineBoundary(at).end;
    return text.substring(0, end.clamp(0, text.length));
  }();

  // A long paragraph. Matching two of them letter by letter takes a few milliseconds, and ten times as many letters would take a hundred times that.
  static const _mostLetters = 600;

  @override
  late final bool fadesAsOne =
      _visible.length > _mostLetters &&
      _visible.characters.take(_mostLetters).string.length < _visible.length;

  @override
  late final List<String> parts = _isCut || fadesAsOne
      ? [_visible]
      : partsOf(_visible);

  @override
  late final bool flows =
      !fadesAsOne &&
      !_isCut &&
      parts.length <= 60 &&
      parts.every((part) => part.characters.length < 2);

  @override
  late final List<Rect> rooms = () {
    if (_isCut || fadesAsOne) return [Offset.zero & size];
    final found = <Rect>[];
    var at = 0;
    for (final part in parts) {
      final boxes = _painter.getBoxesForSelection(
        TextSelection(baseOffset: at, extentOffset: at + part.length),
      );
      at += part.length;
      found.add(
        boxes.isEmpty
            ? Rect.zero
            : boxes
                  .map((box) => box.toRect())
                  .reduce((a, b) => a.expandToInclude(b)),
      );
    }
    // A line from right to left that ends with a break is told to lie as far beside its place as the break would be wide.
    for (final line in _painter.computeLineMetrics()) {
      final end = line.left + line.width;
      final inside = [
        for (final (i, room) in found.indexed)
          if (room.top < line.baseline && room.bottom > line.baseline) i,
      ];
      final off =
          inside.fold(end, (most, i) => math.max(most, found[i].right)) - end;
      // A space at the end of a line is no part of its width either.
      if (off < .5 || !line.hardBreak || direction == TextDirection.ltr) {
        continue;
      }
      for (final i in inside) {
        found[i] = found[i].shift(Offset(-off, 0));
      }
    }
    return found;
  }();

  @override
  Future<List<Placed>> figures(double anchor, Object owner) async {
    final bases = <double>[];
    // A line begins on a whole pixel, and its baseline is drawn on one. The metrics say a number in between, up to half a pixel away.
    final lines = _painter.computeLineMetrics();
    var top = 0.0;
    for (final line in lines) {
      // Not so where a font without these letters makes the line higher.
      final isTold =
          (top + line.height - line.descent - line.baseline).abs() < .02;
      bases.add(
        isTold
            ? top + line.ascent.roundToDouble()
            : (baselineOf(TextBaseline.alphabetic) +
                      line.baseline -
                      lines.first.baseline)
                  .roundToDouble(),
      );
      top += line.height;
    }
    final places = [
      for (final room in rooms)
        (
          at: Offset(
            room.left - anchor * size.width,
            bases.firstWhere(
              (one) => one > room.top && one < room.bottom,
              orElse: () => base,
            ),
          ),
          wide: room.width,
        ),
    ];
    final found = await Future.wait([
      for (var i = 0; i < parts.length; i++)
        TextFigures.of(
          parts[i],
          style,
          direction,
          beside: besideOf(parts, i),
          owner: owner,
        ),
    ], eagerError: true);
    return [
      for (final (i, figure) in found.indexed)
        (figure: figure, at: places[i].at, size: em, wide: places[i].wide),
    ];
  }

  @override
  void paint(Canvas canvas, [Set<int>? only]) {
    if (only == null || only.length == parts.length) {
      return _painter.paint(canvas, Offset.zero);
    }
    if (only.isEmpty) return;
    final kept = _some.indexWhere((one) => setEquals(one.$1, only));
    final some = kept < 0 ? (only, _painted(only)) : _some.removeAt(kept);
    _some.add(some);
    if (_some.length > 6) _some.removeAt(0).$2.dispose();
    some.$2.paint(canvas, Offset.zero);
  }

  // The others are there but clear, so that each stands where it does among them.
  TextPainter _painted(Set<int> only) {
    final spans = <TextSpan>[];
    for (var i = 0; i < parts.length;) {
      final isSeen = only.contains(i);
      final run = StringBuffer();
      while (i < parts.length && only.contains(i) == isSeen) {
        run.write(parts[i++]);
      }
      spans.add(
        TextSpan(
          text: '$run',
          style: isSeen ? null : const TextStyle(color: Color(0x00FFFFFF)),
        ),
      );
    }
    // Keep the same line breaks when only some letters are drawn.
    if (_visible.length < text.length) {
      spans.add(TextSpan(text: text.substring(_visible.length)));
    }
    return _laid(TextSpan(style: style, children: spans));
  }

  @override
  void dispose() {
    _painter.dispose();
    for (final (_, painter) in _some) {
      painter.dispose();
    }
  }
}
