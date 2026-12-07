// How the rows of one group (ComicListSection) take their fill and press marks: as an open menu's rows do, inset a
// few pixels inside the group's rim with the group's corner less that inset, so a lit row is concentric with the
// group, its first and last rows with the group's own corners. A row reaches past the group's padding to that inset
// while its words keep the padding, and the rules next to a lit row (pressed or chosen) stand aside.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Which rows of a group are highlighted, so the rules beside them stand aside. A rule reads the highlighted rows' places as it
/// paints, after every row has its place, and repaints when a row is highlighted or stops being.
typedef ComicRowHighlights = ComicRowLights;

/// The same as [ComicRowHighlights], under its old name.
@Deprecated('Use ComicRowHighlights. This was deprecated in comic_ui 4.1.0.')
class ComicRowLights extends ChangeNotifier {
  RenderBox? _anchor;
  final Set<RenderBox> _highlighted = {};
  bool _disposed = false;

  /// Marks [row] highlighted or not.
  void mark(RenderBox row, bool highlighted) {
    final changed = highlighted
        ? _highlighted.add(row)
        : _highlighted.remove(row);
    if (changed && !_disposed) notifyListeners();
  }

  /// [box]'s vertical span in the group, or null when it is not inside the group.
  (double, double)? spanOf(RenderBox box) {
    final anchor = _anchor;
    if (anchor == null || !anchor.attached || !box.attached || !box.hasSize) {
      return null;
    }
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(anchor),
      Offset.zero & box.size,
    );
    return (rect.top, rect.bottom);
  }

  /// Whether a rule spanning [top] to [bottom] touches a highlighted row's edge.
  bool touches(double top, double bottom) {
    for (final row in _highlighted) {
      final span = spanOf(row);
      if (span == null) continue;
      if ((bottom - span.$1).abs() < 1 || (top - span.$2).abs() < 1) {
        return true;
      }
    }
    return false;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Hands the rows of one group the outline their fill takes, how far they reach past the group's padding on each
/// side, and the group's [ComicRowHighlights].
class ComicRowFrame extends InheritedWidget {
  /// Scopes [shape] over [child].
  const ComicRowFrame({
    super.key,
    required this.shape,
    this.reach = EdgeInsets.zero,
    ComicRowHighlights? highlights,
    @Deprecated('Use highlights. This was deprecated in comic_ui 4.1.0.')
    ComicRowLights? lights,
    required super.child,
  }) : highlights = highlights ?? lights;

  /// Leaves [child] out of the group's frame: a row inside another row's layout keeps its own.
  const ComicRowFrame.off({super.key, required super.child})
    : shape = null,
      reach = EdgeInsets.zero,
      highlights = null;

  /// The outline a row's fill, tint and ring take; null outside a group.
  final OutlinedBorder? shape;

  /// How far a row reaches past the group's padding, left and right; its text keeps the padding.
  final EdgeInsets reach;

  /// The group's highlighted rows.
  final ComicRowHighlights? highlights;

  /// The group's highlighted rows.
  @Deprecated('Use highlights. This was deprecated in comic_ui 4.1.0.')
  ComicRowLights? get lights => highlights;

  static ComicRowFrame? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicRowFrame>();

  /// The nearest group's row outline, or null outside a group.
  static OutlinedBorder? maybeOf(BuildContext context) => _of(context)?.shape;

  /// How far a row reaches past the nearest group's padding.
  static EdgeInsets reachOf(BuildContext context) =>
      _of(context)?.reach ?? EdgeInsets.zero;

  /// The nearest group's highlighted rows.
  static ComicRowHighlights? highlightsOf(BuildContext context) =>
      _of(context)?.highlights;

  /// The nearest group's highlighted rows.
  @Deprecated('Use highlightsOf. This was deprecated in comic_ui 4.1.0.')
  static ComicRowLights? lightsOf(BuildContext context) =>
      highlightsOf(context);

  /// Whether the row stands in another row's layout, beside that row's action ([ComicRowFrame.off]).
  static bool besideAction(BuildContext context) {
    final frame = _of(context);
    return frame != null && frame.shape == null;
  }

  /// What a group's first row adds above itself and its last row below, the group's padding less its rows' inset:
  /// zero for the rows between.
  static EdgeInsets endsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RowEnds>()?.ends ??
      EdgeInsets.zero;

  @override
  bool updateShouldNotify(ComicRowFrame old) =>
      shape != old.shape || reach != old.reach || highlights != old.highlights;
}

/// Where a row stands in its list. [ComicList], [ComicListSection] and a chapter's rows tell each child, through any
/// wrapper around it (a swipe action, a key of its own), so the first row draws no rule above it.
///
/// A row's own `isFirst` overrides it. Rows that stand together inside one child of a list (a column of rows in one
/// panel) all hear that child's place: make them a list of their own.
class ComicListPosition extends InheritedWidget {
  /// Tells [child] whether it is the [first] of its list.
  const ComicListPosition({
    super.key,
    required this.first,
    required super.child,
  });

  /// Whether the child is the first of its list.
  final bool first;

  /// Whether the row at [context] is the first of its list: [own] when the row says, else what its list says, else
  /// false (a row on its own keeps its rule).
  static bool isFirst(BuildContext context, [bool? own]) =>
      own ??
      context.dependOnInheritedWidgetOfExactType<ComicListPosition>()?.first ??
      false;

  @override
  bool updateShouldNotify(ComicListPosition old) => first != old.first;
}

/// A group's rows, one under another at the full width, drawing into the [reach] past their own edges.
class ComicRowGroup extends StatefulWidget {
  /// Creates a group of [children] whose fills take [shape].
  const ComicRowGroup({
    super.key,
    required this.shape,
    required this.reach,
    this.ends = EdgeInsets.zero,
    required this.children,
  });

  /// What the first row adds above itself and the last below.
  final EdgeInsets ends;

  /// The outline a row's fill takes.
  final OutlinedBorder shape;

  /// How far a row reaches past the group's padding.
  final EdgeInsets reach;

  /// Rows in reading order.
  final List<Widget> children;

  @override
  State<ComicRowGroup> createState() => _RowGroupState();
}

class _RowGroupState extends State<ComicRowGroup> {
  final _lights = ComicRowHighlights();

  @override
  void dispose() {
    _lights.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ComicRowFrame(
    shape: widget.shape,
    reach: widget.reach,
    highlights: _lights,
    child: _RowColumn(
      lights: _lights,
      reach: widget.reach,
      children: [
        for (final (i, child) in widget.children.indexed)
          _RowEnds(
            ends: EdgeInsets.only(
              top: i == 0 ? widget.ends.top : 0,
              bottom: i == widget.children.length - 1 ? widget.ends.bottom : 0,
            ),
            // The first and last keep the group's padding; a row among them reaches into it.
            child: Builder(
              builder: (context) => Padding(
                padding: ComicRowFrame.endsOf(context),
                child: ComicListPosition(first: i == 0, child: child),
              ),
            ),
          ),
      ],
    ),
  );
}

class _RowEnds extends InheritedWidget {
  const _RowEnds({required this.ends, required super.child});
  final EdgeInsets ends;
  @override
  bool updateShouldNotify(_RowEnds old) => ends != old.ends;
}

class _RowColumn extends MultiChildRenderObjectWidget {
  const _RowColumn({required this.lights, required this.reach, super.children});
  final ComicRowHighlights lights;
  final EdgeInsets reach;

  @override
  _RenderRowColumn createRenderObject(BuildContext context) =>
      _RenderRowColumn(lights, reach);

  @override
  void updateRenderObject(BuildContext context, _RenderRowColumn renderObject) {
    renderObject
      ..lights = lights
      ..reach = reach;
  }
}

class _RowColumnData extends ContainerBoxParentData<RenderBox> {}

class _RenderRowColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowColumnData> {
  _RenderRowColumn(this._lights, this._reach);
  ComicRowHighlights _lights;
  set lights(ComicRowHighlights value) {
    if (value == _lights) return;
    _lights._anchor = null;
    _lights = value;
    if (attached) _lights._anchor = this;
  }

  EdgeInsets _reach;
  set reach(EdgeInsets value) {
    if (value == _reach) return;
    _reach = value;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _lights._anchor = this;
  }

  @override
  void detach() {
    if (_lights._anchor == this) _lights._anchor = null;
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowColumnData) {
      child.parentData = _RowColumnData();
    }
  }

  // Each row takes the group's whole width and its own height, as a stretched column's do.
  BoxConstraints _inner(BoxConstraints c) => c.hasBoundedWidth
      ? BoxConstraints.tightFor(width: c.maxWidth)
      : const BoxConstraints();

  @override
  double computeMinIntrinsicWidth(double height) {
    var most = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final w = child.getMinIntrinsicWidth(double.infinity);
      if (w > most) most = w;
    }
    return most;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var most = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final w = child.getMaxIntrinsicWidth(double.infinity);
      if (w > most) most = w;
    }
    return most;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var sum = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      sum += child.getMinIntrinsicHeight(width);
    }
    return sum;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var sum = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      sum += child.getMaxIntrinsicHeight(width);
    }
    return sum;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final inner = _inner(constraints);
    var height = 0.0, width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final size = child.getDryLayout(inner);
      height += size.height;
      if (size.width > width) width = size.width;
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void performLayout() {
    final inner = _inner(constraints);
    var y = 0.0, width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(inner, parentUsesSize: true);
      (child.parentData! as _RowColumnData).offset = Offset(0, y);
      y += child.size.height;
      if (child.size.width > width) width = child.size.width;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// A row that reaches [reach] past its own edges, left and right, in what it draws (its fill, its press's shade); it
/// lays out as wide as its place, and a tap and a screen reader reach that place, the one box.
class ComicRowReach extends SingleChildRenderObjectWidget {
  /// Lets [child] reach [reach] past the row's edges.
  const ComicRowReach({super.key, required this.reach, required super.child});

  /// How far past each edge.
  final EdgeInsets reach;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderComicRowReach(reach);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicRowReach renderObject,
  ) {
    renderObject.reach = reach;
  }
}

/// The render object of [ComicRowReach].
class RenderComicRowReach extends RenderShiftedBox {
  /// Lets its child reach [reach] past its edges.
  RenderComicRowReach(this._reach) : super(null);
  EdgeInsets _reach;

  /// How far past each edge.
  set reach(EdgeInsets value) {
    if (value == _reach) return;
    _reach = value;
    markNeedsLayout();
  }

  double get _wide => _reach.left + _reach.right;
  double get _tall => _reach.top + _reach.bottom;

  BoxConstraints _grown(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth + _wide,
    maxWidth: c.hasBoundedWidth ? c.maxWidth + _wide : double.infinity,
    minHeight: c.minHeight + _tall,
    maxHeight: c.hasBoundedHeight ? c.maxHeight + _tall : double.infinity,
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      ((child?.getMinIntrinsicWidth(height) ?? 0) - _wide).clamp(
        0,
        double.infinity,
      );
  @override
  double computeMaxIntrinsicWidth(double height) =>
      ((child?.getMaxIntrinsicWidth(height) ?? 0) - _wide).clamp(
        0,
        double.infinity,
      );
  @override
  double computeMinIntrinsicHeight(double width) =>
      ((child?.getMinIntrinsicHeight(width + _wide) ?? 0) - _tall).clamp(
        0,
        double.infinity,
      );
  @override
  double computeMaxIntrinsicHeight(double width) =>
      ((child?.getMaxIntrinsicHeight(width + _wide) ?? 0) - _tall).clamp(
        0,
        double.infinity,
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final size = child.getDryLayout(_grown(constraints));
    return constraints.constrain(Size(size.width - _wide, size.height - _tall));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_grown(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(
      -_reach.left,
      -_reach.top,
    );
    size = constraints.constrain(
      Size(child.size.width - _wide, child.size.height - _tall),
    );
  }

  // A screen reader outlines the slot, as a tap reaches it; the reach outside is drawn only.
  @override
  Rect? describeSemanticsClip(RenderObject? child) => Offset.zero & size;
}

/// Marks a group's row highlighted while [highlighted], so the rules beside it stand aside.
class ComicRowHighlight extends SingleChildRenderObjectWidget {
  /// Marks [child] highlighted in [highlights] while [highlighted].
  const ComicRowHighlight({
    super.key,
    required this.highlights,
    required this.highlighted,
    required super.child,
  });

  /// The group's highlighted rows.
  final ComicRowHighlights highlights;

  /// Whether the row is highlighted.
  final bool highlighted;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderComicRowHighlight(highlights, highlighted);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicRowHighlight renderObject,
  ) {
    renderObject
      ..highlights = highlights
      ..highlighted = highlighted;
  }
}

/// The same as [ComicRowHighlight].
@Deprecated('Use ComicRowHighlight. This was deprecated in comic_ui 4.1.0.')
class ComicRowLit extends ComicRowHighlight {
  /// Marks [child] highlighted in [lights] while [lit].
  const ComicRowLit({
    super.key,
    required ComicRowLights lights,
    required bool lit,
    required super.child,
  }) : super(highlights: lights, highlighted: lit);

  /// The group's highlighted rows.
  @Deprecated('Use highlights. This was deprecated in comic_ui 4.1.0.')
  ComicRowLights get lights => highlights;

  /// Whether the row is highlighted.
  @Deprecated('Use highlighted. This was deprecated in comic_ui 4.1.0.')
  bool get lit => highlighted;
}

/// The render object of [ComicRowHighlight].
class RenderComicRowHighlight extends RenderProxyBox {
  /// Marks its row highlighted in [highlights] while [highlighted].
  RenderComicRowHighlight(this._highlights, this._highlighted);
  ComicRowHighlights _highlights;

  // The whole row, as the group lays it out: the nearest [ComicRowReach] around this, whose edges meet the rules.
  RenderBox get _row {
    for (var node = parent; node != null; node = node.parent) {
      if (node is RenderComicRowReach) return node;
    }
    return this;
  }

  RenderBox? _marked;

  void _mark() {
    final row = attached && _highlighted ? _row : null;
    if (_marked != null && _marked != row) _highlights.mark(_marked!, false);
    if (row != null) _highlights.mark(row, true);
    _marked = row;
  }

  /// The group's highlighted rows.
  set highlights(ComicRowHighlights value) {
    if (value == _highlights) return;
    if (_marked != null) _highlights.mark(_marked!, false);
    _marked = null;
    _highlights = value;
    _mark();
  }

  bool _highlighted;

  /// Whether the row is highlighted.
  set highlighted(bool value) {
    if (value == _highlighted) return;
    _highlighted = value;
    _mark();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _mark();
  }

  @override
  void detach() {
    if (_marked != null) _highlights.mark(_marked!, false);
    _marked = null;
    super.detach();
  }
}

/// The same as [RenderComicRowHighlight].
@Deprecated(
  'Use RenderComicRowHighlight. This was deprecated in comic_ui 4.1.0.',
)
class RenderComicRowLit extends RenderComicRowHighlight {
  /// Marks its row highlighted in [lights] while [lit].
  RenderComicRowLit(super.lights, super.lit);

  /// The group's highlighted rows.
  @Deprecated('Use highlights. This was deprecated in comic_ui 4.1.0.')
  set lights(ComicRowLights value) => highlights = value;

  /// Whether the row is highlighted.
  @Deprecated('Use highlighted. This was deprecated in comic_ui 4.1.0.')
  set lit(bool value) => highlighted = value;
}
