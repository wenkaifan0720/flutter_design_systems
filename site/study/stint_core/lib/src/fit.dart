import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'words.dart';

/// A week chart's day readings, all in one form: each day's
/// [StintWords.duration] when every one fits its slot on one line, else each
/// day's [StintWords.hours] (h:mm), under a caption naming what they count
/// ([StintWords.logged]).
class WeekReadings {
  const WeekReadings._(this.labels, this.compact);

  /// The readings of [minutes] for slots [slot] wide, set in [style] (merged
  /// over the ambient text style) at the reader's text size.
  factory WeekReadings.fit(
    BuildContext context, {
    required StintWords words,
    required List<int> minutes,
    required TextStyle style,
    required double slot,
  }) {
    final full = [for (final m in minutes) words.duration(m)];
    final fits = full.every((s) => textWidth(context, s, style) <= slot);
    return WeekReadings._(
      fits ? full : [for (final m in minutes) words.hours(m)],
      !fits,
    );
  }

  /// One reading a day, Monday first.
  final List<String> labels;

  /// Whether the readings are h:mm ([StintWords.hours]), under a caption.
  final bool compact;
}

/// Whether the reader's text is large enough that what stands at a row's end,
/// a length or a tag, goes under the row's words: beside them it leaves a
/// phone's column too narrow for a long word.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) >= 1.4;

/// A short name on one line: set smaller where the reader's text size would
/// break or cut its word, as a page's name beside a bar's buttons
/// ('Proyectos') or a place's in the tab bar.
class StintTitle extends StatelessWidget {
  /// [name] in the style around it, or in [style].
  const StintTitle(
    this.name, {
    super.key,
    this.style,
    this.alignment = AlignmentDirectional.centerStart,
  });

  /// The page's, tab's or key's name.
  final String name;

  /// The name's style, merged over the one around it.
  final TextStyle? style;

  /// Where the name stands in a place wider than it.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(name, style: style, softWrap: false),
  );
}

/// [child], a key or a tab bar that would break or cut its [names] in larger
/// text: they grow to twice their size only as far as [letters] letters go.
/// A longer name ('Añadir registro') grows less, so that it stays whole on
/// its line.
///
/// For a look's own part, which draws the words it is given itself; words
/// drawn here fit as a [StintTitle].
class StintFit extends StatelessWidget {
  /// Creates a [StintFit].
  const StintFit({
    super.key,
    required this.names,
    required this.letters,
    required this.child,
  });

  /// The words the part shows, each on a line of its own.
  final List<String> names;

  /// How many letters the part has room for at twice their size.
  final int letters;

  /// The part.
  final Widget child;

  /// How far [names] may grow in a part with room for [letters] letters at
  /// twice their size, for a look that scales its type itself.
  static double scaleFor(List<String> names, {required int letters}) {
    // A Chinese character is as wide as two letters.
    int length(String name) =>
        name.runes.fold(0, (sum, rune) => sum + (rune >= 0x2e80 ? 2 : 1));
    final longest = names.map(length).fold(0, math.max);
    return longest <= letters
        ? double.infinity
        : math.max(1, 2 * letters / longest);
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: scaleFor(names, letters: letters),
    child: child,
  );
}

/// How wide [text] sets on one line in [style] (merged over the ambient text
/// style) at the reader's text size: the line's own width, which on the web
/// can exceed the paragraph's intrinsic width where a line runs through
/// fallback faces (Chinese in a Latin face).
double textWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    textWidthBasis: TextWidthBasis.longestLine,
    maxLines: 1,
  )..layout();
  try {
    return painter.width;
  } finally {
    painter.dispose();
  }
}

/// Two buttons in equal halves of a row when each fits its half at its own
/// width, else one above the other at the full width: their words are never
/// cut or broken to keep the row, whatever the language or text size.
///
/// Each button's own width is its widest intrinsic width: the width it needs
/// on one line. A button that cannot answer that (one built on a
/// [LayoutBuilder]) comes with [measureFirst] and [measureSecond]: the same
/// buttons at their own width, laid out to measure and never shown, focused,
/// touched or announced.
class StintPair extends MultiChildRenderObjectWidget {
  /// [first] at the row's start (on top when stacked), [second] after it.
  StintPair({
    super.key,
    required Widget first,
    required Widget second,
    Widget? measureFirst,
    Widget? measureSecond,
    this.spacing = 8,
    this.runSpacing,
  }) : assert((measureFirst == null) == (measureSecond == null)),
       super(
         children: [
           first,
           second,
           if (measureFirst != null && measureSecond != null)
             for (final measure in [measureFirst, measureSecond])
               ExcludeFocus(
                 child: ExcludeSemantics(
                   child: IgnorePointer(
                     child: TickerMode(enabled: false, child: measure),
                   ),
                 ),
               ),
         ],
       );

  /// The space between the halves of the row.
  final double spacing;

  @override
  MultiChildRenderObjectElement createElement() => _PairElement(this);

  /// The space between the stacked buttons; null: [spacing].
  final double? runSpacing;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderStintPair(
    spacing: spacing,
    runSpacing: runSpacing ?? spacing,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderStintPair renderObject) {
    renderObject
      ..spacing = spacing
      ..runSpacing = runSpacing ?? spacing
      ..textDirection = Directionality.of(context);
  }
}

/// Keeps the measuring copies off stage, as [Offstage] keeps its child:
/// finders and inspectors see the two buttons shown.
class _PairElement extends MultiChildRenderObjectElement {
  _PairElement(StintPair super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    var shown = 0;
    visitChildren((child) {
      if (shown++ < 2) visitor(child);
    });
  }
}

class _PairData extends ContainerBoxParentData<RenderBox> {}

/// The render object of [StintPair].
class RenderStintPair extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PairData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PairData>,
        RelayoutWhenSystemFontsChangeMixin {
  RenderStintPair({
    required this._spacing,
    required this._runSpacing,
    required this._textDirection,
  });

  double get spacing => _spacing;
  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double get runSpacing => _runSpacing;
  double _runSpacing;
  set runSpacing(double value) {
    if (value == _runSpacing) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // Fonts that land after a layout (Chinese on the web, fetched on first
  // use) change the words' widths, and the words then lay out again on their
  // own, below the buttons: the pair lays both buttons out afresh, words and
  // all, and decides again.
  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    void relayout(RenderObject o) {
      o.markNeedsLayout();
      o.visitChildren(relayout);
    }

    visitChildren(relayout);
  }

  /// Whether the last layout set the two side by side.
  bool get sideBySide => _sideBySide;
  bool _sideBySide = true;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PairData) child.parentData = _PairData();
  }

  /// The two buttons shown.
  List<RenderBox> get _shown => getChildrenAsList().take(2).toList();

  /// Their measuring copies, if any.
  List<RenderBox> get _measures => getChildrenAsList().skip(2).toList();

  @override
  double computeMinIntrinsicWidth(double height) => _shown.fold(
    0,
    (w, c) =>
        w > c.getMinIntrinsicWidth(height) ? w : c.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _shown.fold<double>(0, (w, c) => w + c.getMaxIntrinsicWidth(height)) +
      spacing;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _shown.fold<double>(0, (h, c) => h + c.getMinIntrinsicHeight(width)) +
      runSpacing;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _shown.fold<double>(0, (h, c) => h + c.getMaxIntrinsicHeight(width)) +
      runSpacing;

  /// Whether both fit their halves of [width] on one line each. Measuring
  /// copies are laid out, so only during layout.
  bool _fits(double width) {
    final measures = _measures;
    // Every copy, whether or not the one before it fits: a child left without
    // a layout can't ask for one when it changes.
    for (final c in measures) {
      c.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
    }
    if (!width.isFinite) return false;
    final half = (width - spacing) / 2;
    if (measures.isNotEmpty) {
      return measures.every((c) => c.size.width <= half + 0.5);
    }
    return _shown.every(
      (c) => c.getMaxIntrinsicWidth(double.infinity) <= half + 0.5,
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    if (_measures.isNotEmpty) {
      assert(
        debugCannotComputeDryLayout(
          reason: 'A StintPair with measuring copies lays them out to measure.',
        ),
      );
      return Size.zero;
    }
    final width = constraints.maxWidth;
    if (_fits(width)) {
      final half = BoxConstraints.tightFor(width: (width - spacing) / 2);
      final height = _shown.fold<double>(0, (h, c) {
        final child = c.getDryLayout(half).height;
        return child > h ? child : h;
      });
      return constraints.constrain(Size(width, height));
    }
    final full = width.isFinite ? width : computeMaxIntrinsicWidth(0);
    final whole = BoxConstraints.tightFor(width: full);
    final height = _shown.fold<double>(
      runSpacing,
      (h, c) => h + c.getDryLayout(whole).height,
    );
    return constraints.constrain(Size(full, height));
  }

  /// Whether words in [box] break onto a second line or are cut, as laid
  /// out: each paragraph's words, set on one line, against the width its
  /// parent gave it. The web's intrinsic widths run short for some text
  /// (Chinese in a fallback face), so a half that seemed wide enough can
  /// still break them; a line's own width does not.
  static bool _broken(RenderObject box) {
    var broken = false;
    void visit(RenderObject o) {
      if (broken) return;
      if (o is RenderParagraph && _overflows(o)) {
        broken = true;
        return;
      }
      o.visitChildren(visit);
    }

    visit(box);
    return broken;
  }

  /// Whether [p]'s words, on one line, are wider than [p] may be.
  static bool _overflows(RenderParagraph p) {
    final width = p.constraints.maxWidth;
    if (!width.isFinite) return false;
    var inline = false;
    p.text.visitChildren((span) {
      inline = span is PlaceholderSpan;
      return !inline;
    });
    // Words around inline widgets need their sizes: what the layout says.
    if (inline) return p.didExceedMaxLines;
    final painter = TextPainter(
      text: p.text,
      textDirection: p.textDirection,
      textScaler: p.textScaler,
      locale: p.locale,
      strutStyle: p.strutStyle,
      textHeightBehavior: p.textHeightBehavior,
      textWidthBasis: TextWidthBasis.longestLine,
      maxLines: 1,
    )..layout();
    try {
      // A label the least bit wider than its room is cut; a thousandth is only
      // the sums' own rounding.
      return painter.width > width + .001;
    } finally {
      painter.dispose();
    }
  }

  @override
  void performLayout() {
    final children = _shown;
    final width = constraints.maxWidth;
    final half = (width - spacing) / 2;
    // The width each needs on one line: a half too narrow for either
    // stacks them, each over the whole width; so do words that break at the
    // half all the same.
    _sideBySide = _fits(width);
    if (_sideBySide) {
      var height = 0.0;
      for (final c in children) {
        c.layout(BoxConstraints.tightFor(width: half), parentUsesSize: true);
        if (c.size.height > height) height = c.size.height;
      }
      _sideBySide = !children.any(_broken);
      if (_sideBySide) {
        for (final (i, c) in children.indexed) {
          // Side by side, the two stand equally tall.
          if (c.size.height < height) {
            c.layout(
              BoxConstraints.tightFor(width: half, height: height),
              parentUsesSize: true,
            );
          }
          final start = i * (half + spacing);
          (c.parentData! as _PairData).offset = Offset(
            textDirection == TextDirection.rtl ? width - start - half : start,
            0,
          );
        }
        size = constraints.constrain(Size(width, height));
        return;
      }
    }
    final full = width.isFinite ? width : computeMaxIntrinsicWidth(0);
    var y = 0.0;
    for (final (i, c) in children.indexed) {
      if (i > 0) y += runSpacing;
      c.layout(BoxConstraints.tightFor(width: full), parentUsesSize: true);
      (c.parentData! as _PairData).offset = Offset(0, y);
      y += c.size.height;
    }
    size = constraints.constrain(Size(full, y));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final c in _shown.reversed) {
      final offset = (c.parentData! as _PairData).offset;
      final hit = result.addWithPaintOffset(
        offset: offset,
        position: position,
        hitTest: (result, transformed) =>
            c.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _shown.forEach(visitor);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final c in _shown) {
      context.paintChild(c, (c.parentData! as _PairData).offset + offset);
    }
  }
}

/// [children] as equal columns of one height while each can be [minWidth]
/// wide at the reader's text size, else one under the other.
class StintColumns extends StatelessWidget {
  const StintColumns({
    super.key,
    required this.children,
    required this.minWidth,
    this.spacing = 8,
  });

  final List<Widget> children;
  final double minWidth, spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final column =
          (box.maxWidth - spacing * (children.length - 1)) / children.length;
      if (column < MediaQuery.textScalerOf(context).scale(minWidth)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: children,
        );
      }
      return _LevelRow(spacing: spacing, children: children);
    },
  );
}

/// Equal columns, each at least as tall as the tallest. An [IntrinsicHeight]
/// would do the same for children that can answer how tall they would be; a
/// chart, built for the width it gets, can't.
class _LevelRow extends MultiChildRenderObjectWidget {
  const _LevelRow({required this.spacing, required super.children});

  final double spacing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLevelRow(spacing, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderLevelRow renderObject) {
    renderObject
      ..spacing = spacing
      ..textDirection = Directionality.of(context);
  }
}

class _RenderLevelRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PairData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PairData> {
  _RenderLevelRow(this._spacing, this._textDirection);

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PairData) child.parentData = _PairData();
  }

  double _column(double width) =>
      (width - _spacing * (childCount - 1)) / childCount;

  double _tallest(double Function(RenderBox child) height) =>
      getChildrenAsList().fold(
        0,
        (tallest, child) => math.max(tallest, height(child)),
      );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest((child) => child.getMinIntrinsicHeight(_column(width)));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest((child) => child.getMaxIntrinsicHeight(_column(width)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final column = BoxConstraints.tightFor(
      width: _column(constraints.maxWidth),
    );
    return constraints.constrain(
      Size(
        constraints.maxWidth,
        _tallest((child) => child.getDryLayout(column).height),
      ),
    );
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth, column = _column(width);
    final own = BoxConstraints.tightFor(width: column);
    final height = _tallest(
      (child) => (child..layout(own, parentUsesSize: true)).size.height,
    );
    for (final (i, child) in getChildrenAsList().indexed) {
      // A height to reach, not a tight one: a child that grows later must
      // still lay the row out again. The tallest hears it too: a pane that
      // rounds its own height up draws its frame to the height it is given.
      child.layout(own.copyWith(minHeight: height), parentUsesSize: true);
      final start = i * (column + _spacing);
      (child.parentData! as _PairData).offset = Offset(
        _textDirection == TextDirection.rtl ? width - start - column : start,
        0,
      );
    }
    size = constraints.constrain(Size(width, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
