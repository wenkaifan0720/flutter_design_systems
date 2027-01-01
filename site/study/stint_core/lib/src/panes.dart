import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawKeepClearEdge, RawPageKeys, RawToasterKeepClear, rawReduceMotionOf;

import 'models.dart' show Place;
import 'page_turn.dart';

/// Where a list and its detail show their notices. Side by side, each pane
/// has a toaster of its own, so a notice stands in the pane it is about and
/// never across the seam between them; narrow, the list is the page and the
/// detail a page pushed over it, both under the app's toaster.
class PaneNotices {
  /// Notices in panes, each in the look's [toaster].
  PaneNotices(this.toaster);

  /// The look's toaster around a pane.
  final Widget Function(Widget pane) toaster;

  final GlobalKey _list = GlobalKey(debugLabel: 'list pane notices');
  final GlobalKey _detail = GlobalKey(debugLabel: 'detail pane notices');

  /// Whether a list-detail [width] wide sets its panes side by side: from
  /// 840, the expanded window class, as `RawListDetail` does by default.
  static bool sideBySideAt(double width) => width >= 840;

  /// [child], the list pane, in a toaster of its own when [sideBySide], and
  /// a pane Tab walks whole ([StintPane]). The list keeps its state as the
  /// window crosses the width.
  Widget list({required bool sideBySide, required Widget child}) {
    final keyed = KeyedSubtree(key: _list, child: child);
    return sideBySide ? StintPane.list(child: toaster(keyed)) : keyed;
  }

  /// [child], the detail pane, in a toaster of its own when [sideBySide], and
  /// a pane Tab walks whole ([StintPane]).
  Widget detail({required bool sideBySide, required Widget child}) => sideBySide
      ? StintPane.detail(
          child: toaster(
            _DetailPane(
              child: KeyedSubtree(key: _detail, child: child),
            ),
          ),
        )
      : child;

  /// Where a notice about the list shows from: inside the list's toaster
  /// when it has one, else [fallback].
  BuildContext forList(BuildContext fallback) =>
      _list.currentContext ?? fallback;

  /// Where a notice about the open item shows from: inside the detail's
  /// toaster when it has one, else [fallback].
  BuildContext forDetail(BuildContext fallback) =>
      _detail.currentContext ?? fallback;
}

/// The panes of a page, as the keyboard walks them.
enum StintPaneKind {
  /// The page under the app's bars and beside its sidebar: all a place shows.
  body,

  /// A list beside its detail.
  list,

  /// The open item beside its list.
  detail,

  /// What belongs to a page, at the window's end.
  side,
}

/// Where a page ends beside the notch of a phone held sideways. Flutter tells of the
/// same room at both sides.
enum StintNotch {
  /// At the window's end; at its start stand the places, which keep clear of it.
  atEnd,

  /// At both sides: the places stand over or under the page.
  atBoth,

  /// Nowhere: it goes on under the notch, and keeps what one reads and presses clear
  /// of it itself.
  under,
}

class _BesideNotch extends StatelessWidget {
  const _BesideNotch({required this.notch, required this.child});

  final StintNotch notch;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (notch == StintNotch.under) return child;
    final room = MediaQuery.paddingOf(context);
    final both = notch == StintNotch.atBoth;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return Padding(
      padding: EdgeInsets.only(
        left: both || !ltr ? room.left : 0,
        right: both || ltr ? room.right : 0,
      ),
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        removeRight: true,
        child: child,
      ),
    );
  }
}

/// [child] as one pane of the page, which Tab walks whole.
///
/// Read in one reading order, a page of panes side by side zigzags by
/// height: from the list's search to the task's first crumb, back to the
/// list's filters, then the task's tabs. As a [FocusTraversalGroup] each pane
/// is one stop among its neighbours, so Tab finishes the app's bars and its
/// sidebar, then the page: the list, then the open task. Shift+Tab walks the
/// same path back. The panes keep the reading order among them, so right to
/// left they follow the mirrored layout.
class StintPane extends StatelessWidget {
  /// The page under the app's bars and beside its sidebar.
  const StintPane.body({
    super.key,
    this.policy,
    this.centred = false,
    this.notch = StintNotch.atEnd,
    this.place,
    required this.child,
  }) : kind = StintPaneKind.body,
       side = null;

  /// A list beside its detail.
  const StintPane.list({super.key, this.side, required this.child})
    : kind = StintPaneKind.list,
      notch = StintNotch.under,
      place = null,
      centred = false,
      policy = null;

  /// The open item beside its list.
  const StintPane.detail({super.key, required this.child})
    : kind = StintPaneKind.detail,
      notch = StintNotch.under,
      place = null,
      centred = false,
      side = null,
      policy = null;

  /// What belongs to a page, in a pane that keeps to the window's end.
  const StintPane.side({super.key, required this.child})
    : kind = StintPaneKind.side,
      notch = StintNotch.under,
      place = null,
      centred = false,
      side = null,
      policy = null;

  /// Which pane it is.
  final StintPaneKind kind;

  /// The look's own order inside it, where its package has one;
  /// [StintPaneTraversalPolicy] when null.
  final FocusTraversalPolicy? policy;

  /// Whether the look keeps its pages in the middle of a wide window itself:
  /// what the window leaves beside them ([WideWindow.beside]) is then none of
  /// theirs.
  final bool centred;

  /// Where its page ends beside the notch of a phone held sideways.
  final StintNotch notch;

  /// The place of a page that isn't the one the app is at ([PageTurn.place]).
  final Place? place;

  /// What stays free at each side of a list whose width changes; by its width
  /// when null.
  final double? side;

  /// What the pane holds.
  final Widget child;

  /// The nearest pane round [context], or null outside every pane.
  static StintPaneKind? of(BuildContext context) =>
      context.findAncestorWidgetOfExactType<StintPane>()?.kind;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy:
        policy ??
        StintPaneTraversalPolicy(
          // The look's own way of bringing what Tab goes to into view.
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
    child: switch (kind) {
      StintPaneKind.body => WideWindow._(
        side: centred ? 0 : WideWindow.sideOf(context),
        // Page Down scrolls the page, also where the look has no shell round it.
        child: _BesideNotch(
          notch: notch,
          child: RawPageKeys(
            child: PageTurn(place: place, child: child),
          ),
        ),
      ),
      // A list on its own, as a table is, is the page.
      StintPaneKind.list => LayoutBuilder(
        builder: (context, box) => WideWindow._(
          side:
              side ??
              (box.maxWidth > WideWindow.widest / 2
                  ? WideWindow.beside(context)
                  : 0),
          child: child,
        ),
      ),
      StintPaneKind.detail || StintPaneKind.side => child,
    },
  );
}

/// Parts of a page that Tab goes through before it goes on beside them: a
/// column of Today.
///
/// It keeps the look's own way of bringing what Tab goes to into view. A
/// [FocusTraversalGroup] without a policy has Flutter's, which scrolls only the
/// way the key goes: from the foot of one column Tab went to the head of the
/// next, and the page stayed where it was.
class StintGroup extends StatelessWidget {
  /// [child] as one group for Tab.
  const StintGroup({super.key, required this.child});

  /// The parts.
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: ReadingOrderTraversalPolicy(
      requestFocusCallback: FocusTraversalGroup.maybeOf(context)
          ?.requestFocusCallback,
    ),
    child: child,
  );
}

/// The ways to the places at the window's start, beside the page.
///
/// Notices stand in the middle of the page and keep clear of it, and Tab goes
/// through it in one piece, from its top: read with the page in one order, what
/// stands further from the edge than its rows came after all of them. Its rows
/// keep their turn as they scroll under what stands at its foot.
class StintSide extends StatelessWidget {
  /// The list or the rail [child].
  const StintSide({super.key, required this.child});

  /// The list or the rail.
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: StintPaneTraversalPolicy(
      requestFocusCallback: FocusTraversalGroup.maybeOf(context)
          ?.requestFocusCallback,
    ),
    child: RawToasterKeepClear(edge: RawKeepClearEdge.start, child: child),
  );
}

/// A row of the side list, whole in sight once it is [open]: in a low window the
/// chats begin under the list's foot. The arrow keys go through the rows, as
/// through [StintSideRow]s.
class StintOpenRow extends StatefulWidget {
  /// The row [child].
  const StintOpenRow({super.key, required this.open, required this.child});

  /// Whether what it leads to is open.
  final bool open;

  /// The row.
  final Widget child;

  @override
  State<StintOpenRow> createState() => _StintOpenRowState();
}

class _StintOpenRowState extends State<StintOpenRow> {
  @override
  void initState() {
    super.initState();
    if (widget.open) _show();
  }

  @override
  void didUpdateWidget(StintOpenRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && !oldWidget.open) {
      _show(rawReduceMotionOf(context) ? Duration.zero : _slide);
    }
  }

  static const _slide = Duration(milliseconds: 200);

  void _show([Duration duration = Duration.zero]) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.open) return;
        final row = context.findRenderObject()! as RenderBox;
        row.showOnScreen(
          rect: (Offset.zero & row.size).inflate(12),
          duration: duration,
          curve: Curves.easeOut,
        );
      });

  @override
  Widget build(BuildContext context) => StintSideRow(child: widget.child);
}

/// A row of the side list, from which Up, Down, Home and End go to another.
class StintSideRow extends StatefulWidget {
  /// The row [child].
  const StintSideRow({super.key, required this.child});

  /// The row.
  final Widget child;

  @override
  State<StintSideRow> createState() => _StintSideRowState();
}

class _StintSideRowState extends State<StintSideRow> {
  final _node = _RowNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final rows = _node.rows, at = rows.indexOf(_node);
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => at + 1,
      LogicalKeyboardKey.arrowUp => at - 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => rows.length - 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    final control = rows[to.clamp(0, rows.length - 1)].control;
    if (to != at && control != null) {
      final focus =
          FocusTraversalGroup.maybeOf(context)?.requestFocusCallback ??
          FocusTraversalPolicy.defaultTraversalRequestFocusCallback;
      focus(
        control,
        alignmentPolicy: to < at
            ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    includeSemantics: false,
    onKeyEvent: _key,
    child: widget.child,
  );
}

/// Where a row of the side list is among the others.
class _RowNode extends FocusNode {
  _RowNode()
    : super(
        debugLabel: 'StintSideRow',
        canRequestFocus: false,
        skipTraversal: true,
      );

  /// What takes the focus in the row.
  FocusNode? get control => descendants
      .where((node) => node.canRequestFocus && !node.skipTraversal)
      .firstOrNull;

  /// The rows from top to bottom.
  List<_RowNode> get rows => [
    ...nearestScope!.descendants.whereType<_RowNode>().where(
      (row) => row.control != null,
    ),
  ]..sort((a, b) => a.rect.top.compareTo(b.rect.top));
}

/// A page in a window wider than Stint is drawn for.
///
/// Up to [widest] a page takes the room beside the side list. In a wider window
/// it stays about as it is at [widest] and stands in the middle of its room: the
/// look's ground and the lines of its bars run on to the window's edge, and what
/// stands on them doesn't. A list beside its detail keeps its edge, and the
/// detail stands in the middle of the room beside it.
class WideWindow extends InheritedWidget {
  const WideWindow._({required this.side, required super.child});

  /// The widest window a page fills: beside the side list, about 1200 for its
  /// cards and charts.
  static const double widest = 1440;

  /// What the window leaves at each side of the page.
  final double side;

  /// What the window leaves at each side of the page round [context]: nothing
  /// up to [widest], and nothing in a list beside its detail.
  static double beside(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WideWindow>()?.side ?? 0;

  /// [padding] of a page's scroll view, and what the window leaves beside the
  /// page.
  static EdgeInsetsGeometry padding(
    BuildContext context,
    EdgeInsetsGeometry padding,
  ) => padding.add(EdgeInsets.symmetric(horizontal: beside(context)));

  /// What the window leaves at each side of a page, in whole pixels so the
  /// lines of the page stay sharp: for a bar that stands over the page, outside
  /// its pane. In a page, [beside].
  static double sideOf(BuildContext context) => math.max(
    0,
    ((MediaQuery.sizeOf(context).width - widest) / 2).floorToDouble(),
  );

  @override
  bool updateShouldNotify(WideWindow oldWidget) => side != oldWidget.side;
}

/// A page that is one column, its bar and all, [width] wide with its margins and
/// in the middle of its room.
///
/// The page then finds nothing beside it ([WideWindow]). What a wheel or a finger
/// does in the room it leaves is done at its margin, so a talk scrolls from there,
/// too.
class PageColumn extends StatelessWidget {
  /// [child] at most as wide as [width] says.
  const PageColumn({
    super.key,
    this.runsOn = false,
    required this.width,
    required this.child,
  });

  /// Whether the page keeps its room and sets its column itself, as wide as
  /// [widthOf] says: its bar runs over the whole of it.
  final bool runsOn;

  /// How wide the page is at most, asked where nothing is left beside it. When
  /// null the page keeps its room and what is beside it.
  final double Function(BuildContext context)? width;

  /// The page.
  final Widget child;

  /// How wide the column of the page round [context] is at most, with its
  /// margins, or null where the page is as wide as any.
  static double? widthOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ColumnWidth>()?.width;

  @override
  Widget build(BuildContext context) => WideWindow._(
    side: width == null ? WideWindow.beside(context) : 0,
    child: Builder(
      builder: (context) {
        final width = this.width?.call(context);
        return _Column(
          width: runsOn || width == null ? double.infinity : width,
          child: _ColumnWidth(width: width, child: child),
        );
      },
    ),
  );
}

class _ColumnWidth extends InheritedWidget {
  const _ColumnWidth({required this.width, required super.child});

  final double? width;

  @override
  bool updateShouldNotify(_ColumnWidth old) => width != old.width;
}

class _Column extends SingleChildRenderObjectWidget {
  const _Column({required this.width, super.child});

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderColumn(width);

  @override
  void updateRenderObject(BuildContext context, _RenderColumn column) =>
      column.width = width;
}

class _RenderColumn extends RenderShiftedBox {
  _RenderColumn(this._width) : super(null);

  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final width = math.min(_width, size.width);
    child!.layout(BoxConstraints.tightFor(width: width, height: size.height));
    // On a whole pixel, so the lines of the page stay sharp.
    (child!.parentData! as BoxParentData).offset = Offset(
      ((size.width - width) / 2).floorToDouble(),
      0,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final start = (child!.parentData! as BoxParentData).offset.dx;
    final end = start + child!.size.width;
    final at = position.dx < start
        ? start + 1
        : position.dx >= end
        ? end - 1
        : position.dx;
    return result.addWithPaintOffset(
      offset: Offset(start + position.dx - at, 0),
      position: position,
      hitTest: (result, place) => child!.hitTest(result, position: place),
    );
  }
}

/// A page laid out by its look, in the middle of its room in a wide window.
///
/// [builder] gets what the page leaves beside it, at its start and at its end,
/// and how wide it is between the two, its margins and all. Up to
/// [WideWindow.widest] a page begins at the start and takes the room, or as much
/// of it as [widest] lets it; from there on it moves to the middle as the window
/// grows.
class WidePage extends StatelessWidget {
  /// A page at most [widest] wide, and [narrower] in a wide window.
  const WidePage({
    super.key,
    this.widest = double.infinity,
    this.narrower,
    this.column = double.infinity,
    required this.builder,
  });

  /// The most the look lets the page take.
  final double widest;

  /// The most it takes in a wide window, for a page whose forms stand at its
  /// start with room beside them: the bar over them ends where they do.
  final double? narrower;

  /// The width of the column the look itself keeps in the middle of its screen,
  /// with the page at the column's start.
  final double column;

  /// Lays the page out.
  final Widget Function(
    BuildContext context,
    EdgeInsetsDirectional beside,
    double width,
  )
  builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final spare = 2 * WideWindow.beside(context);
      final room = math.min(box.maxWidth, column);
      var width = math.min(widest, math.min(box.maxWidth - spare, room));
      if (narrower case final narrower?) {
        width = math.max(math.min(narrower, width), width - spare);
      }
      final start = math.max(
        0.0,
        math.min(spare, ((room - width) / 2).floorToDouble()),
      );
      return builder(
        context,
        EdgeInsetsDirectional.only(
          start: start,
          end: math.max(0, room - width - start),
        ),
        width,
      );
    },
  );
}

/// A page's bar in a wide window: its title and its keys keep to the page's
/// edges, and its [strip] runs on to the window's.
class WideBar extends StatelessWidget {
  /// [child] with its [strip] beside it.
  const WideBar({
    super.key,
    this.beside,
    this.column = double.infinity,
    this.strip,
    required this.child,
  });

  /// [child] over a page that begins [start] from its room's start, as wide as
  /// it is over the page at [WideWindow.widest]: from the page's start to the
  /// window's end.
  static Widget across({
    required double start,
    Widget? strip,
    required Widget child,
  }) => Builder(
    builder: (context) => WideBar(
      beside: EdgeInsetsDirectional.only(
        start: start,
        end: start == 0
            ? 0
            : math.max(0, 2 * WideWindow.beside(context) - start),
      ),
      strip: strip,
      child: child,
    ),
  );

  /// What the page leaves beside it; what the window leaves when null.
  final EdgeInsetsDirectional? beside;

  /// The width of the column the look keeps its page in, in the middle of its
  /// screen, when [beside] counts from there ([WidePage.column]).
  final double column;

  /// The bar with nothing in it; null for a bar that draws no strip.
  final Widget? strip;

  /// The bar.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = WideWindow.beside(context);
    final beside =
        this.beside ?? EdgeInsetsDirectional.only(start: side, end: side);
    if (beside.horizontal == 0) return child;
    if (column.isFinite) {
      return LayoutBuilder(
        builder: (_, box) {
          final side = math.max(0.0, (box.maxWidth - column) / 2);
          return WideBar(
            beside: beside + EdgeInsetsDirectional.only(start: side, end: side),
            strip: strip,
            child: child,
          );
        },
      );
    }
    if (strip == null) return Padding(padding: beside, child: child);
    final place = beside.resolve(Directionality.of(context));
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: ClipPath(
              clipper: _BarClip(place, beside: true),
              clipBehavior: Clip.hardEdge,
              child: strip,
            ),
          ),
        ),
        ClipPath(
          clipper: _BarClip(place, beside: false),
          clipBehavior: Clip.hardEdge,
          child: Padding(padding: beside, child: child),
        ),
      ],
    );
  }
}

/// The room of a [WideBar]'s child, or what is [beside] it, a little inside the
/// child's edges: a line or a shadow of a bar that thins out there runs on. Over
/// and under the bar nothing is cut.
class _BarClip extends CustomClipper<Path> {
  const _BarClip(this.place, {required this.beside});
  final EdgeInsets place;
  final bool beside;

  static const double _seam = 6, _open = 200;

  @override
  Path getClip(Size size) {
    double inside(double edge) => edge == 0 ? 0 : edge + _seam;
    final (top, bottom) = (-_open, size.height + _open);
    final (left, right) = (
      inside(place.left),
      size.width - inside(place.right),
    );
    return beside
        ? (Path()
            ..addRect(Rect.fromLTRB(0, top, left, bottom))
            ..addRect(Rect.fromLTRB(right, top, size.width, bottom)))
        : (Path()..addRect(Rect.fromLTRB(left, top, right, bottom)));
  }

  @override
  bool shouldReclip(_BarClip old) => place != old.place || beside != old.beside;
}

/// A page whose own layout stands at its start, further in in a wide window:
/// in the middle of its room, or as near to it as the window has grown.
class WideStart extends StatelessWidget {
  /// [child] stands [width] wide at its start.
  const WideStart({super.key, required this.width, required this.child});

  /// How wide what [child] shows is.
  final double width;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) => WidePage(
    narrower: width,
    builder: (_, beside, _) => Padding(
      padding: EdgeInsetsDirectional.only(start: beside.start),
      child: child,
    ),
  );
}

/// A pane's reading order, with each scroll view in it walked whole and
/// kept where its viewport stands: a key that stands over a list as it
/// scrolls (a floating New task, a pinned Save) comes before or after the
/// list's rows, never between two of them as they pass under it. Placed by
/// its first row instead, a list scrolled down (its first built row above
/// the pane's top keys) would move in the order as it scrolled, and Shift+Tab
/// would not retrace Tab.
class StintPaneTraversalPolicy extends ReadingOrderTraversalPolicy {
  /// A pane's reading order, its scroll views walked whole.
  StintPaneTraversalPolicy({super.requestFocusCallback});

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final sorted = super.sortDescendants(descendants, currentNode).toList();
    final views = <FocusNode, ScrollableState?>{
      for (final node in sorted) node: _outerView(node),
    };
    if (views.values.every((view) => view == null)) return sorted;
    // Each scroll view's controls, in their reading order, under the
    // viewport's rect.
    final units = <ScrollableState, List<FocusNode>>{};
    for (final node in sorted) {
      final view = views[node];
      if (view != null) units.putIfAbsent(view, () => []).add(node);
    }
    final rtl =
        Directionality.maybeOf(currentNode.context!) == TextDirection.rtl;
    final pending = [
      for (final MapEntry(key: view, value: nodes) in units.entries)
        (rect: _rectOf(view) ?? nodes.first.rect, nodes: nodes),
    ]..sort((a, b) => a.rect.top.compareTo(b.rect.top));
    final out = <FocusNode>[];
    for (final node in sorted) {
      if (views[node] != null) continue;
      while (pending.isNotEmpty &&
          !_before(node.rect, pending.first.rect, rtl)) {
        out.addAll(pending.removeAt(0).nodes);
      }
      out.add(node);
    }
    for (final unit in pending) {
      out.addAll(unit.nodes);
    }
    return out;
  }

  /// Whether a control at [node] comes before a scroll view at [view]: it
  /// stands above it, or beside it on its leading side.
  static bool _before(Rect node, Rect view, bool rtl) {
    if (node.bottom <= view.top + 1) return true;
    if (node.top >= view.bottom - 1) return false;
    return rtl ? node.left >= view.right - 1 : node.right <= view.left + 1;
  }

  static Rect? _rectOf(ScrollableState view) {
    final box = view.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  /// The outermost scroll view round [node] inside the group this policy
  /// sorts, or null.
  ScrollableState? _outerView(FocusNode node) {
    final context = node.context;
    if (context == null) return null;
    ScrollableState? view;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is FocusTraversalGroup && identical(widget.policy, this)) {
        return false;
      }
      if (element is StatefulElement && element.state is ScrollableState) {
        view = element.state as ScrollableState;
      }
      return true;
    });
    return view;
  }
}

/// A page as wide as its place, under the tabs that turn it into a list beside
/// its detail and back: Team, whose other view is Projects.
///
/// Tabs that change the page stand in one place on all of its pages, so the
/// pointer that pressed one is still on it, and their mark goes from word to
/// word and nowhere else. On a wide window the [tabs] stand here as they do
/// over the list, at its edge and as wide as it is, with the [body] under them
/// from the same edge, at most [measure] wide, and in the middle of a wider
/// window ([WideWindow]). Where the list is the page, the
/// two are as wide as the page.
///
/// It stands in the look's own page, held to no measure there: what the page
/// leaves of the [place] beside it are its margins, the same as the list's.
class TabbedPage extends StatelessWidget {
  /// A [body] under [tabs] in a place [place] wide.
  const TabbedPage({
    super.key,
    required this.place,
    required this.tabs,
    required this.body,
    required this.spacing,
    this.measure = double.infinity,
    this.margins,
    this.seam = 0,
    this.listWidth = 400,
  });

  /// How wide the place is, the page's margins and all.
  final double place;

  /// The control over the place's views.
  final Widget tabs;

  /// What the view shows.
  final Widget body;

  /// The room between the [tabs] and the [body].
  final double spacing;

  /// The widest the [body] goes beside no list.
  final double measure;

  /// The page's margins, both sides together, where the page keeps to a
  /// column of its own: its width then says nothing of them.
  final double? margins;

  /// What the line between the list and its detail takes from the list.
  final double seam;

  /// The list pane's width, its margins and all.
  final double listWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final page = box.maxWidth;
      final sideBySide = PaneNotices.sideBySideAt(place);
      final list = listWidth - seam - (margins ?? place - page);
      final width = sideBySide ? math.min(measure, page) : page;
      final start = math.min(
        2 * WideWindow.beside(context),
        ((page - width) / 2).floorToDouble(),
      );
      return SizedBox(
        width: page,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing,
          children: [
            SizedBox(width: sideBySide ? list : page, child: tabs),
            Padding(
              padding: EdgeInsetsDirectional.only(start: start),
              child: SizedBox(width: width, child: body),
            ),
          ],
        ),
      );
    },
  );
}

/// Marks a detail pane with a toaster of its own.
class _DetailPane extends InheritedWidget {
  const _DetailPane({required super.child});

  @override
  bool updateShouldNotify(_DetailPane oldWidget) => false;
}

/// Room at the end of a detail pane's scroll for the pane's notices: an
/// action scrolled to the end (Save) stands above a notice rather than under
/// it, as Material moves its floating button clear of a snack bar. It takes
/// room only in a detail pane of [PaneNotices]; narrow, the detail is a page
/// under the app's toaster, which keeps its foot clear.
class ToastClearance extends StatelessWidget {
  /// Room for the look's notice band, [band] tall at text scale 1 (a notice
  /// and its margin over the pane's foot), and 8 more above it, less the
  /// [after] the scroll already ends with under the action.
  const ToastClearance({super.key, required this.band, required this.after});

  /// The look's notice band at text scale 1.
  final double band;

  /// The room the scroll already ends with under the action.
  final double after;

  @override
  Widget build(BuildContext context) {
    if (context.dependOnInheritedWidgetOfExactType<_DetailPane>() == null) {
      return const SizedBox.shrink();
    }
    final room = MediaQuery.textScalerOf(context).scale(band) + 8 - after;
    return SizedBox(height: room > 0 ? room : 0);
  }
}

/// The parts of Settings: from [twoFrom] of width on in two equal columns, the
/// preferences beside the rest; one under the other, at most [measure] wide,
/// where there is less room.
class SettingsColumns extends StatelessWidget {
  /// Creates a [SettingsColumns].
  const SettingsColumns({
    super.key,
    required this.account,
    required this.preferences,
    required this.target,
    required this.about,
    this.signOut,
    required this.spacing,
    this.measure = 680,
  });

  /// The width that holds two columns.
  static const double twoFrom = 760;

  /// Who is signed in, the preferences, the weekly target and About.
  final Widget account, preferences, target, about;

  /// The button that signs out, where the [account] does not hold it.
  final Widget? signOut;

  /// The room between the parts, across and down.
  final double spacing;

  /// The most one column takes.
  final double measure;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, page) {
      Widget column(List<Widget> parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: parts,
      );
      if (page.maxWidth < twoFrom) {
        return Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: measure),
            child: column([account, preferences, target, about, ?signOut]),
          ),
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing,
        children: [
          Expanded(child: column([account, ?signOut, target, about])),
          Expanded(child: preferences),
        ],
      );
    },
  );
}
