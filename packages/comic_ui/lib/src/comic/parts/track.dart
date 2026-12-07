// One trough for every row of choices Comic draws (segmented buttons, tabs, the pager and the stepper): a single rim
// around cells that stand side by side with no dividers, and, where one cell is chosen, a floating thumb. The thumb is
// the trough's own outline moved in by the rim and one gap on every side (concentric: each corner is the trough's
// less that inset, floored at zero; a capsule's thumb is a capsule), and it slides from cell to cell on the motion
// tokens. Cells take one width, so no choice reads larger than another, and a cell's words never move when it is
// chosen: only their ink changes.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;

import '../press.dart';
import '../styled.dart';
import '../theme.dart';
import '../knobs.dart' show ComicSpace;
import 'pop.dart';

/// The trough: [shape] filled with [fill] and ringed by [side], holding [cells] in reading order.
///
/// The trough stands exactly a field's height. A cell gets the trough's whole height, the border's bands above and below
/// it included (the border is drawn over the cells), so its press is the trough's full target and the smallest tap target
/// never makes the trough taller than the field beside it; what a cell draws stands the border and [gap] in from the
/// trough's outline, in [cellShape] ([shape] inset by the border and [gap]). With [selectedIndex] set, the thumb, [thumb]-filled
/// in [cellShape], sits under that cell and slides when [selectedIndex] changes (a cut under Reduce Motion).
///
/// With [equal] every cell takes the widest one's width (or [cellWidth] where the row is unbounded), shrinking all
/// alike where the row is narrower; without it each cell takes its own width and [grow] cells share what is left.
class ComicTrack extends StatelessWidget {
  /// Creates a trough.
  const ComicTrack({
    super.key,
    required this.shape,
    BorderSide? side,
    @Deprecated('Use side. This was deprecated in comic_ui 4.1.0.')
    BorderSide? rim,
    required this.fill,
    required this.cells,
    this.thumb,
    int? selectedIndex,
    @Deprecated('Use selectedIndex. This was deprecated in comic_ui 4.1.0.')
    int? lit,
    this.gap = ComicTrack.inset,
    this.equal = true,
    this.stackWhenNarrow = false,
    this.expand = false,
    this.cellWidth,
    this.grow = const {},
    this.minHeight,
  }) : assert(side != null || rim != null, 'A ComicTrack needs a side.'),
       side = side ?? rim ?? BorderSide.none,
       selectedIndex = selectedIndex ?? lit;

  /// The gap between the thumb and the inside of the track's border.
  static const double inset = 2;

  /// The trough's outline.
  final OutlinedBorder shape;

  /// The trough's border.
  final BorderSide side;

  /// The trough's border.
  @Deprecated('Use side. This was deprecated in comic_ui 4.1.0.')
  BorderSide get rim => side;

  /// The trough's fill.
  final Color fill;

  /// The thumb's fill.
  final Color? thumb;

  /// The chosen cell, from zero; null draws no thumb.
  final int? selectedIndex;

  /// The chosen cell, from zero; null draws no thumb.
  @Deprecated('Use selectedIndex. This was deprecated in comic_ui 4.1.0.')
  int? get lit => selectedIndex;

  /// The space between the border and a cell's surface.
  final double gap;

  /// Whether every cell takes one width.
  final bool equal;

  /// Whether choices stack when their labels would otherwise shrink: when even with the space beside each label at its
  /// least ([ComicTrackCell.leastPadding]) the labels don't fit side by side.
  final bool stackWhenNarrow;

  /// Whether the cells share the whole width a bounded row offers, as they share a least width they are given; a
  /// track that hugs takes only the width its cells need. An unbounded row hugs either way.
  final bool expand;

  /// One cell's width where the row is unbounded; null takes the widest cell's.
  final double? cellWidth;

  /// Cells, by position, that take the width the others leave when [equal] is false.
  final Set<int> grow;

  /// The least outer height; null takes a field's.
  final double? minHeight;

  /// The cells, in reading order.
  final List<Widget> cells;

  /// The outline a cell's surface, tint and focus print take inside a trough of [shape] with [side].
  static OutlinedBorder cellShape(
    OutlinedBorder shape,
    BorderSide rim, [
    double gap = inset,
  ]) => comicInsetShape(shape, rim.width + gap);

  /// A field's height at [context]: the trough stands as tall as the fields beside it, and under large text as tall
  /// as a field's words need ([comicOneLineHeight]).
  static double fieldHeight(BuildContext context) {
    final t = ComicTheme.of(context);
    return math.max(
      math.max(comicTargetOf(context), t.density.height(48)),
      comicOneLineHeight(
        context,
        comicFieldText(t),
        t.borderWidth(2.5),
        capHeight: t.typeface.text.capHeight ?? .7,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inner = cellShape(shape, side, gap);
    final still = rawReduceMotionOf(context);
    final motion = ComicMotion.of(context);
    final height = minHeight ?? fieldHeight(context);
    final selected = selectedIndex;
    return ComicTrough(
      shape: shape,
      side: side,
      fill: fill,
      thumb: thumb,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: selected?.toDouble() ?? -1),
        duration: still || selected == null ? Duration.zero : motion.state,
        curve: motion.standard,
        builder: (context, at, _) => _Cells(
          thumbAt: selected == null ? null : at,
          thumbShape: inner,
          thumb: thumb,
          gap: gap,
          equal: equal,
          stackWhenNarrow: stackWhenNarrow,
          expand: expand,
          cellWidth: cellWidth == null
              ? null
              : math.max(0, cellWidth! - 2 * side.width / cells.length),
          grow: grow,
          height: math.max(0, height),
          rim: side.width,
          direction: Directionality.of(context),
          children: cells,
        ),
      ),
    );
  }
}

/// A trough round cells it does not lay out: [shape] filled with [fill] and ringed by [side] over [child], which stands
/// the border in from each end and spans the border's bands above and below, as a [ComicTrack]'s cells do (a tab bar's strip
/// sits in it). With [clip] the child is cut to the outline, for a strip that scrolls under the border.
class ComicTrough extends StatelessWidget {
  /// Creates a trough round [child].
  const ComicTrough({
    super.key,
    required this.shape,
    BorderSide? side,
    @Deprecated('Use side. This was deprecated in comic_ui 4.1.0.')
    BorderSide? rim,
    required this.fill,
    required this.child,
    this.clip = false,
    this.thumb,
  }) : assert(side != null || rim != null, 'A ComicTrough needs a side.'),
       side = side ?? rim ?? BorderSide.none;

  /// The chosen cell's fill, which a focused chosen cell pops on.
  final Color? thumb;

  /// The trough's outline.
  final OutlinedBorder shape;

  /// The trough's border, drawn over the child.
  final BorderSide side;

  /// The trough's border, drawn over the child.
  @Deprecated('Use side. This was deprecated in comic_ui 4.1.0.')
  BorderSide get rim => side;

  /// The trough's fill.
  final Color fill;

  /// Whether the child is cut to [shape].
  final bool clip;

  /// The cells.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Widget cells = Padding(
      padding: EdgeInsets.symmetric(horizontal: side.width),
      child: child,
    );
    return _TrackRim(
      rim: side.width,
      fill: fill,
      thumb: thumb,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: fill, shape: shape),
          child: clip
              ? ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: Directionality.of(context),
                  ),
                  child: cells,
                )
              : cells,
        ),
      ),
    );
  }
}

/// The border's width, for the parts of a trough's cells: a cell spans the border's bands, its surface stands inside them.
class _TrackRim extends InheritedWidget {
  const _TrackRim({
    required this.rim,
    required super.child,
    this.fill,
    this.thumb,
  });

  final double rim;

  /// The trough's fill and its thumb's, which a focused cell pops on.
  final Color? fill, thumb;

  static _TrackRim? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TrackRim>();

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TrackRim>()?.rim ?? 0;

  @override
  bool updateShouldNotify(_TrackRim old) =>
      rim != old.rim || fill != old.fill || thumb != old.thumb;
}

/// A cell's surface inside a trough: [child] centred [gap] inside the cell, with the press's marks in [shape], so its
/// tint and its focus print are concentric with the trough and the thumb. Where the row is too narrow for a cell's words they
/// shrink on one line rather than break, so every cell keeps one height and its text their place.
class ComicTrackCell extends StatelessWidget {
  /// Creates a cell.
  const ComicTrackCell({
    super.key,
    required this.states,
    required this.shape,
    required this.child,
    this.gap = ComicTrack.inset,
    this.padding = const EdgeInsets.symmetric(horizontal: ComicSpace.gap),
    this.wrap = false,
    this.leastPadding,
    this.overlay,
    this.fill,
    this.side,
  });

  /// The least space beside the text, a side, that [padding] gives down to before the text wraps or shrink; null keeps
  /// [padding] whole. Its least width (its min intrinsic width) is then its text's whole width and this space, which a
  /// track that stacks ([ComicTrack.stackWhenNarrow]) reads to keep a row while only the space is short.
  final double? leastPadding;

  /// A styled part's tint for these states, drawn as given.
  final Color? overlay;

  /// The cell's own fill in [shape], under its marks: a cell highlighted on its own where several can be on at once (a toggle
  /// group), as the thumb lights one.
  final Color? fill;

  /// A disabled cell's state border when supplied by its part style.
  final BorderSide? side;

  /// The press's states.
  final Set<WidgetState> states;

  /// The cell's outline: the trough's less the border and [gap].
  final OutlinedBorder shape;

  /// What the cell says.
  final Widget child;

  /// The space between the border and the part.
  final double gap;

  /// Whether the label can use more than one line.
  final bool wrap;

  /// The space inside the part: by default 14, so with the trough's 2.5 border and the 2 px [gap] an end cell's words
  /// stand on a text field's keyline ([comicFieldTextStart]) from the trough's outline.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final track = _TrackRim._of(context);
    final ground =
        fill ??
        (states.contains(WidgetState.selected) ? track?.thumb : null) ??
        track?.fill;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: gap,
        vertical: gap + _TrackRim.of(context),
      ),
      child: ComicStateDecoration(
        decoration: fill == null && side == null
            ? const BoxDecoration()
            : ShapeDecoration(
                color: fill,
                shape: side == null ? shape : shape.copyWith(side: side),
              ),
        // Cells stand side by side inside the rim, so the keyboard's cell pops inside itself, as a row does.
        child: ComicPopInside(
          child: ComicHighlight(
            states: states,
            shape: shape,
            overlay: overlay,
            ringGap: ground,
            child: _GivingPadding(
              padding: padding.resolve(Directionality.of(context)),
              least: leastPadding,
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: wrap
                    ? child
                    : FittedBox(fit: BoxFit.scaleDown, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A face's room round its words: [padding] while the face is wide enough, and where [least] is set, the side room
// gives alike down to [least] a side before the words have less than their whole width. Its min intrinsic width is
// the words' whole width and that least room; its max, the words and [padding].
class _GivingPadding extends SingleChildRenderObjectWidget {
  const _GivingPadding({
    required this.padding,
    required this.least,
    required super.child,
  });

  final EdgeInsets padding;
  final double? least;

  @override
  _RenderGivingPadding createRenderObject(BuildContext context) =>
      _RenderGivingPadding(padding, least);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderGivingPadding renderObject,
  ) {
    renderObject
      ..padding = padding
      ..least = least;
  }
}

class _RenderGivingPadding extends RenderShiftedBox {
  _RenderGivingPadding(this._padding, this._least) : super(null);

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  double? _least;
  set least(double? value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  // Each side's least room.
  double get _leastLeft =>
      _least == null ? _padding.left : math.min(_padding.left, _least!);
  double get _leastRight =>
      _least == null ? _padding.right : math.min(_padding.right, _least!);

  // The room left and right of the words in a face [width] wide.
  (double, double) _sides(double width) {
    final full = _padding.horizontal, floor = _leastLeft + _leastRight;
    if (_least == null || !width.isFinite || full <= floor) {
      return (_padding.left, _padding.right);
    }
    final words = child?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    final sides = (width - words).clamp(floor, full);
    final t = (full - sides) / (full - floor);
    return (
      _padding.left - (_padding.left - _leastLeft) * t,
      _padding.right - (_padding.right - _leastRight) * t,
    );
  }

  BoxConstraints _inner(BoxConstraints constraints) {
    final (left, right) = _sides(constraints.maxWidth);
    return constraints.deflate(
      EdgeInsets.fromLTRB(left, _padding.top, right, _padding.bottom),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final h = math.max(0.0, height - _padding.vertical);
    if (_least == null) {
      return (child?.getMinIntrinsicWidth(h) ?? 0) + _padding.horizontal;
    }
    return (child?.getMaxIntrinsicWidth(h) ?? 0) + _leastLeft + _leastRight;
  }

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(math.max(0.0, height - _padding.vertical)) ??
          0) +
      _padding.horizontal;

  @override
  double computeMinIntrinsicHeight(double width) {
    final (left, right) = _sides(width);
    return (child?.getMinIntrinsicHeight(math.max(0.0, width - left - right)) ??
            0) +
        _padding.vertical;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final (left, right) = _sides(width);
    return (child?.getMaxIntrinsicHeight(math.max(0.0, width - left - right)) ??
            0) +
        _padding.vertical;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (left, right) = _sides(constraints.maxWidth);
    final inner = child?.getDryLayout(_inner(constraints)) ?? Size.zero;
    return constraints.constrain(
      Size(inner.width + left + right, inner.height + _padding.vertical),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final result = child?.getDryBaseline(_inner(constraints), baseline);
    return result == null ? null : result + _padding.top;
  }

  @override
  void performLayout() {
    final child = this.child;
    final (left, right) = _sides(constraints.maxWidth);
    if (child == null) {
      size = constraints.constrain(Size(left + right, _padding.vertical));
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(left, _padding.top);
    size = constraints.constrain(
      Size(
        child.size.width + left + right,
        child.size.height + _padding.vertical,
      ),
    );
  }
}

class _Cells extends MultiChildRenderObjectWidget {
  const _Cells({
    required this.thumbAt,
    required this.thumbShape,
    required this.thumb,
    required this.gap,
    required this.equal,
    required this.stackWhenNarrow,
    required this.expand,
    required this.cellWidth,
    required this.grow,
    required this.height,
    required this.rim,
    required this.direction,
    required super.children,
  });

  final double? thumbAt;
  final OutlinedBorder thumbShape;
  final Color? thumb;
  final double gap;
  final bool equal;
  final bool stackWhenNarrow;
  final bool expand;
  final double? cellWidth;
  final Set<int> grow;
  final double height;
  final double rim;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCells()
    ..thumbAt = thumbAt
    ..thumbShape = thumbShape
    ..thumb = thumb
    ..gap = gap
    ..equal = equal
    ..stackWhenNarrow = stackWhenNarrow
    ..expand = expand
    ..cellWidth = cellWidth
    ..grow = grow
    ..least = height
    ..rim = rim
    ..direction = direction;

  @override
  void updateRenderObject(BuildContext context, _RenderCells cells) => cells
    ..thumbAt = thumbAt
    ..thumbShape = thumbShape
    ..thumb = thumb
    ..gap = gap
    ..equal = equal
    ..stackWhenNarrow = stackWhenNarrow
    ..expand = expand
    ..cellWidth = cellWidth
    ..grow = grow
    ..least = height
    ..rim = rim
    ..direction = direction;
}

class _CellData extends ContainerBoxParentData<RenderBox> {}

class _RenderCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellData> {
  double? _thumbAt;
  set thumbAt(double? v) {
    if (v == _thumbAt) return;
    _thumbAt = v;
    markNeedsPaint();
  }

  OutlinedBorder? _thumbShape;
  set thumbShape(OutlinedBorder v) {
    if (v == _thumbShape) return;
    _thumbShape = v;
    markNeedsPaint();
  }

  Color? _thumb;
  set thumb(Color? v) {
    if (v == _thumb) return;
    _thumb = v;
    markNeedsPaint();
  }

  double _gap = 0;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsPaint();
  }

  bool _equal = true;
  set equal(bool v) {
    if (v == _equal) return;
    _equal = v;
    markNeedsLayout();
  }

  bool _expand = false;
  set expand(bool v) {
    if (v == _expand) return;
    _expand = v;
    markNeedsLayout();
  }

  bool _stackWhenNarrow = false;
  set stackWhenNarrow(bool value) {
    if (value == _stackWhenNarrow) return;
    _stackWhenNarrow = value;
    markNeedsLayout();
  }

  double? _cellWidth;
  set cellWidth(double? v) {
    if (v == _cellWidth) return;
    _cellWidth = v;
    markNeedsLayout();
  }

  Set<int> _grow = const {};
  set grow(Set<int> v) {
    if (setEquals(v, _grow)) return;
    _grow = v;
    markNeedsLayout();
  }

  double _least = 0;
  set least(double v) {
    if (v == _least) return;
    _least = v;
    markNeedsLayout();
  }

  double _rim = 0;
  set rim(double v) {
    if (v == _rim) return;
    _rim = v;
    markNeedsPaint();
  }

  TextDirection _direction = TextDirection.ltr;
  set direction(TextDirection v) {
    if (v == _direction) return;
    _direction = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellData) child.parentData = _CellData();
  }

  List<RenderBox> get _kids => getChildrenAsList();

  /// Each cell's width and the row's height under [constraints].
  (List<double>, double, bool) _measure(BoxConstraints constraints) {
    final kids = _kids;
    if (kids.isEmpty) return (const [], _least, false);
    final room = constraints.maxWidth;
    List<double> widths;
    var stacked = false;
    if (_equal) {
      // [_cellWidth] stands only in an unbounded row; a bounded one hugs the widest cell.
      var one =
          (room.isFinite ? null : _cellWidth) ??
          kids
              .map((k) => k.getMaxIntrinsicWidth(double.infinity))
              .reduce(math.max);
      if (room.isFinite && one * kids.length > room) {
        // Equal cells too wide for the row (large text, a narrow phone): an equal cell would shrink only the longest
        // words. Each cell takes its own words' width instead, the room left shared out; past that, every cell's
        // words shrink by one factor, its face's own room (a default face's padding and gap) held.
        final natural = [
          for (final k in kids) k.getMaxIntrinsicWidth(double.infinity),
        ];
        final sum = natural.fold<double>(0, (a, b) => a + b);
        final n = kids.length;
        // The least width a cell keeps its words whole in: its words and the least room beside them.
        final least = _stackWhenNarrow && sum > room
            ? [
                for (var i = 0; i < n; i++)
                  math.min(
                    natural[i],
                    kids[i].getMinIntrinsicWidth(double.infinity),
                  ),
              ]
            : natural;
        final give = sum - least.fold<double>(0, (a, b) => a + b);
        if (sum <= room) {
          widths = [for (final w in natural) w + (room - sum) / n];
        } else if (_stackWhenNarrow && sum - give <= room) {
          // Only the room beside the words is short: each cell gives of its room alike before the row stacks.
          final share = (sum - room) / give;
          widths = [
            for (var i = 0; i < n; i++)
              natural[i] - (natural[i] - least[i]) * share,
          ];
        } else if (_stackWhenNarrow) {
          stacked = true;
          widths = List.filled(n, room);
        } else {
          const pad = 2 * (14 + ComicTrack.inset);
          final words = natural.map((w) => math.max(0.0, w - pad));
          final total = words.fold<double>(0, (a, b) => a + b);
          final s = total <= 0
              ? 0.0
              : ((room - n * pad) / total).clamp(0.0, 1.0);
          widths = [
            for (final w in natural)
              math.min(w, pad) + s * math.max(0.0, w - pad),
          ];
          final drawn = widths.fold<double>(0, (a, b) => a + b);
          // A row too narrow for even the faces' own room: the cells shrink together.
          if (drawn > room) widths = [for (final w in widths) w * room / drawn];
        }
      } else {
        // Given more than it needs (a tab bar across its column), the cells share it: the fill covers its cells. A
        // track that fills ([ComicTrack.expand]) is given the whole bounded row.
        final given = _expand && room.isFinite ? room : constraints.minWidth;
        if (given > one * kids.length) one = given / kids.length;
        widths = List.filled(kids.length, one);
      }
    } else {
      widths = [
        for (var i = 0; i < kids.length; i++)
          _grow.contains(i) ? 0 : kids[i].getMaxIntrinsicWidth(double.infinity),
      ];
      final fixed = widths.fold<double>(0, (a, b) => a + b);
      final growing = [
        for (var i = 0; i < kids.length; i++)
          if (_grow.contains(i)) i,
      ];
      if (growing.isNotEmpty) {
        final wanted = [
          for (final i in growing)
            kids[i].getMaxIntrinsicWidth(double.infinity),
        ];
        final left = room.isFinite
            ? math.max(0.0, room - fixed)
            : wanted.fold<double>(0, (a, b) => a + b);
        final each = room.isFinite ? left / growing.length : null;
        for (var k = 0; k < growing.length; k++) {
          widths[growing[k]] = each ?? wanted[k];
        }
      } else if (room.isFinite && fixed > room) {
        final k = room / fixed;
        widths = [for (final w in widths) w * k];
      }
    }
    var height = _least;
    for (var i = 0; i < kids.length; i++) {
      height = math.max(height, kids[i].getMaxIntrinsicHeight(widths[i]));
    }
    return (widths, stacked ? height * kids.length : height, stacked);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) {
    final kids = _kids;
    if (kids.isEmpty) return 0;
    if (_equal) {
      return kids.length *
          kids
              .map((k) => k.getMaxIntrinsicWidth(double.infinity))
              .reduce(math.max);
    }
    return kids.fold<double>(
      0,
      (a, k) => a + k.getMaxIntrinsicWidth(double.infinity),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _measure(BoxConstraints(maxWidth: width)).$2;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _measure(BoxConstraints(maxWidth: width)).$2;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (widths, height, stacked) = _measure(constraints);
    return constraints.constrain(
      Size(
        stacked ? widths.first : widths.fold<double>(0, (a, b) => a + b),
        height,
      ),
    );
  }

  final List<Rect> _cells = [];

  @override
  void performLayout() {
    final (widths, height, stacked) = _measure(constraints);
    final total = stacked
        ? widths.first
        : widths.fold<double>(0, (a, b) => a + b);
    size = constraints.constrain(Size(total, height));
    _cells.clear();
    var x = _direction == TextDirection.rtl ? size.width : 0.0;
    final kids = _kids;
    for (var i = 0; i < kids.length; i++) {
      final w = widths[i];
      final cellHeight = stacked ? size.height / kids.length : size.height;
      kids[i].layout(BoxConstraints.tight(Size(w, cellHeight)));
      final left = stacked
          ? 0.0
          : _direction == TextDirection.rtl
          ? x - w
          : x;
      final top = stacked ? i * cellHeight : 0.0;
      (kids[i].parentData! as _CellData).offset = Offset(left, top);
      _cells.add(Rect.fromLTWH(left, top, w, cellHeight));
      x = _direction == TextDirection.rtl ? x - w : x + w;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final at = _thumbAt, thumb = _thumb, shape = _thumbShape;
    if (at != null && thumb != null && shape != null && _cells.isNotEmpty) {
      final i = at.clamp(0, _cells.length - 1).toDouble();
      final from = _cells[i.floor()], to = _cells[i.ceil()];
      // The cells span the rim's bands above and below; the thumb stands the rim and the gap inside the outline.
      final rect = EdgeInsets.symmetric(
        horizontal: _gap,
        vertical: _gap + _rim,
      ).deflateRect(Rect.lerp(from, to, i - i.floor())!);
      context.canvas.drawPath(
        shape.getOuterPath(rect.shift(offset), textDirection: _direction),
        Paint()..color = thumb,
      );
    }
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The same as [comicFieldTextStart].
@Deprecated('Use comicFieldTextStart. This was deprecated in comic_ui 4.1.0.')
const double comicFieldWords = comicFieldTextStart;

/// Where a boxed control's words start inside its box, before density: a text field's 16 inside its 2.5 border. Fields,
/// selects and choices stacked in a panel share it, so their words stand on one inner keyline.
const double comicFieldTextStart = 16 + 2.5;

/// The same as [comicFieldTextStartAt].
@Deprecated('Use comicFieldTextStartAt. This was deprecated in comic_ui 4.1.0.')
double comicFieldWordsAt(ComicThemeData t) => comicFieldTextStartAt(t);

/// [comicFieldTextStart] under [t]'s density.
double comicFieldTextStartAt(ComicThemeData t) => t.density
    .padding(const EdgeInsets.symmetric(horizontal: comicFieldTextStart))
    .left;

/// The space inside a picker's box under [t]'s density: its text on [comicFieldTextStart], as a text field's; a select's
/// list sets its text on [EdgeInsetsDirectional.start].
EdgeInsetsDirectional comicFieldInset(ComicThemeData t) {
  final p = t.density.padding(
    const EdgeInsets.symmetric(
      horizontal: comicFieldTextStart,
      vertical: ComicSpace.close,
    ),
  );
  return EdgeInsetsDirectional.fromSTEB(p.left, p.top, p.right, p.bottom);
}

/// The width from which a button stretched by its parent keeps its content's width ([ComicButtonWidthLimit]) at 600 up.
const double comicDropdownMost = 320;

/// [field], a dropdown's closed part with its label, taking the width its column gives it at every size, as a text
/// field beside it does (Material's form fields do the same); a form that wants it narrower gives it a narrower box.
/// The part is marked ([ComicAnchorBox]) so a menu anchored on the space around it opens from the part.
Widget comicDropdownWidth(BuildContext context, Widget field) =>
    ComicAnchorBox(child: field);

/// Marks a dropdown's drawn surface inside the space [comicDropdownWidth] gives it; [comicAnchorBoxOf] finds it.
class ComicAnchorBox extends SingleChildRenderObjectWidget {
  /// Creates a [ComicAnchorBox].
  const ComicAnchorBox({super.key, super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) => _RenderAnchorBox();
}

class _RenderAnchorBox extends RenderProxyBox {}

/// The box a menu opens from when anchored on [root]: the one marked part under [root] (a labelled field's box,
/// not its label), or [root] itself when there is none or more than one.
RenderBox comicAnchorBoxOf(RenderBox root) {
  final faces = <RenderBox>[];
  void find(RenderObject at) {
    if (at is _RenderAnchorBox) {
      faces.add(at);
      return;
    }
    at.visitChildren(find);
  }

  find(root);
  return faces.length == 1 ? faces.single : root;
}

/// Keeps a button at its content width on screens at least 600 pixels wide
/// when its parent would stretch it beyond [comicDropdownMost].
class ComicButtonWidthLimit extends SingleChildRenderObjectWidget {
  /// Creates a [ComicButtonWidthLimit].
  const ComicButtonWidthLimit({super.key, required Widget super.child});

  @override
  RenderShiftedBox createRenderObject(BuildContext context) =>
      _RenderButtonRoom(
        ComicTheme.of(context).width >= 600,
        Directionality.of(context),
      );

  @override
  void updateRenderObject(BuildContext context, RenderShiftedBox renderObject) {
    (renderObject as _RenderButtonRoom)
      ..wide = ComicTheme.of(context).width >= 600
      ..direction = Directionality.of(context);
  }
}

/// The same as [ComicButtonWidthLimit].
@Deprecated('Use ComicButtonWidthLimit. This was deprecated in comic_ui 4.1.0.')
class ComicButtonRoom extends ComicButtonWidthLimit {
  /// Creates a [ComicButtonRoom].
  const ComicButtonRoom({super.key, required super.child});
}

class _RenderButtonRoom extends RenderShiftedBox {
  _RenderButtonRoom(this._wide, this._direction) : super(null);

  bool _wide;
  set wide(bool value) {
    if (value == _wide) return;
    _wide = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  bool _holds(BoxConstraints c) => _wide && c.minWidth > comicDropdownMost;

  BoxConstraints _inner(RenderBox child, BoxConstraints c) {
    final words = child.getMaxIntrinsicWidth(
      c.hasBoundedHeight ? c.maxHeight : double.infinity,
    );
    return c.copyWith(minWidth: 0, maxWidth: math.min(c.maxWidth, words));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    if (!_holds(constraints)) return child.getDryLayout(constraints);
    final face = child.getDryLayout(_inner(child, constraints));
    return constraints.constrain(face);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final data = child.parentData! as BoxParentData;
    if (!_holds(constraints)) {
      child.layout(constraints, parentUsesSize: true);
      size = child.size;
      data.offset = Offset.zero;
      return;
    }
    child.layout(_inner(child, constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    data.offset = Offset(
      _direction == TextDirection.rtl ? size.width - child.size.width : 0,
      (size.height - child.size.height) / 2,
    );
  }
}

/// A one-line field's words: what [ComicTrack.fieldHeight] makes space for.
TextStyle comicFieldText(ComicThemeData t) =>
    t.type.text(16, 1.3, weight: FontWeight.w600);

/// The same as [comicOneLineHeight].
@Deprecated('Use comicOneLineHeight. This was deprecated in comic_ui 4.1.0.')
double comicWordsRoom(
  BuildContext context,
  TextStyle style,
  double rim, {
  double capHeight = 0.7,
}) => comicOneLineHeight(context, style, rim, capHeight: capHeight);

/// The height a one-line part takes for its text in [style], at the text size in force at [context], to keep their
/// glyphs [ComicSpace.tight] clear of an outline [borderWidth] wide, with their capitals ([capHeight] of the size) on its
/// middle as a label's are, and their ends on the field keyline ([comicFieldTextStart]) clear of a capsule's round end.
/// Shantell Sans's glyphs stand taller than its line: at 130% text a 40 field (compact density, the smallest) cut into
/// its text's space.
double comicOneLineHeight(
  BuildContext context,
  TextStyle style,
  double borderWidth, {
  double capHeight = 0.7,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  final reach = _glyphs[(style, scaler, capHeight)] ??= _measureGlyphs(
    style,
    scaler,
    capHeight,
  );
  // Half the words' box with its clearance, and how far its end stands in from the outline's inner edge.
  final half = reach + ComicSpace.tight;
  final end = comicFieldTextStart - borderWidth - ComicSpace.tight;
  // A round end of radius r holds the box's corner where (r - end)² + half² <= r².
  final radius = end > 0
      ? math.max(half, (half * half + end * end) / (2 * end))
      : half;
  return (2 * (radius + borderWidth)).ceilToDouble();
}

final _glyphs = <(TextStyle, TextScaler, double), double>{};
var _glyphsListen = false;

// The glyphs' farther reach from their capitals' middle.
double _measureGlyphs(TextStyle style, TextScaler scaler, double capHeight) {
  if (!_glyphsListen) {
    // A face loaded after a measure changes its glyphs.
    _glyphsListen = true;
    PaintingBinding.instance.systemFonts.addListener(_glyphs.clear);
  }
  if (_glyphs.length > 64) _glyphs.clear();
  final painter = TextPainter(
    text: TextSpan(text: 'Hg', style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final boxes = painter.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: 2),
  );
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  painter.dispose();
  if (boxes.isEmpty) return 0;
  final middle = baseline - scaler.scale(style.fontSize ?? 14) * capHeight / 2;
  final top = boxes.map((b) => b.top).reduce(math.min);
  final bottom = boxes.map((b) => b.bottom).reduce(math.max);
  return math.max(middle - top, bottom - middle);
}
