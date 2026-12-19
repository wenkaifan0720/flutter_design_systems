import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

/// One tab of a [PixelTabBar].
///
/// {@category Navigation}
@immutable
class PixelTab {
  /// A tab reading [label].
  const PixelTab({
    required this.label,
    this.badge,
    this.enabled = true,
    this.statesController,
  });

  /// Its words: usually a [Text].
  final Widget label;

  /// A count or a mark of its own, at the end of its words: usually a
  /// [PixelBadge] (`PixelBadge(label: '2', semanticLabel: '2 unread')`), so
  /// it reads as the tab's and not the whole bar's. The tab is as wide as its
  /// words and it, and no taller for it (the bar keeps its height when the
  /// count goes); a screen reader hears it after the tab's name.
  final Widget? badge;

  /// Whether it can be chosen.
  final bool enabled;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;
}

/// A tab's face in [states]: raised in the tray with a bar of the fill
/// colour under its words when [selected], a dither when hovered or held.
/// For a tab bar of an app's own.
///
/// {@category Navigation}
class PixelTabSurface extends StatelessWidget {
  /// A tab face reading [label].
  const PixelTabSurface({
    super.key,
    required this.label,
    this.badge,
    this.states = const {},
    this.selected = false,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// A count or a mark at the end of its words, as [PixelTab.badge].
  final Widget? badge;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Whether it is the chosen tab.
  final bool selected;

  /// Overrides, over [PixelThemeData.tabStyle], as [PixelTabBar.style]
  /// reads them.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final disabled = states.contains(WidgetState.disabled);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final look = PixelStyleOf(
      [style, theme.tabStyle],
      {...states, if (selected) WidgetState.selected},
    );
    final ink = disabled
        ? c.textFaint
        : look.words(selected ? c.text : c.textMuted);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 6, top: 2, right: 6, bottom: 3);
    final bar = look.ramp(c.fill);
    Widget words(AlignmentGeometry alignment) => pixelLabel(
      label,
      style: look.text(theme.textTheme.label),
      color: ink,
      alignment: alignment,
    );
    return RawTapTargetPadding(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: PixelPaint(
          painter: (canvas) {
            final s = PixelShape.box(
              canvas.width,
              canvas.height,
              PixelCorners.small,
            );
            if (selected) {
              final face = c.isDark ? c.key.face : c.surface.light;
              canvas.shape(s, face);
              if (theme.effects.bevels) {
                final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
                canvas
                  ..runs(
                    light,
                    c.isDark ? c.key.light : const Color(0xFFFFFFFF),
                  )
                  ..runs(shade, c.isDark ? c.key.shade : c.well.band);
              }
              canvas
                ..runs(s.outline(), c.well.edge)
                ..rect(3, canvas.height - 3, canvas.width - 6, 1, bar.face);
            } else if (hovered || pressed) {
              canvas.ditherShape(
                s,
                pressed ? c.well.band : c.well.light,
                pressed ? 16 : 8,
              );
            }
            if (disabled) canvas.ditherShape(s, c.well.face, 8);
          },
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              grid.art(room.left),
              grid.art(room.top),
              grid.art(room.right),
              grid.art(room.bottom),
            ),
            child: switch (badge) {
              null => words(AlignmentDirectional.center),
              final badge => Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: words(AlignmentDirectional.centerStart)),
                  const PixelGapX(3),
                  // On the words' line, its extra height in the tab's own
                  // room: the tab stands as tall with a count as without, so
                  // the bar keeps its height when the count goes.
                  Align(heightFactor: 0, child: badge),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// A tab bar: tabs in a sunken tray; the chosen one stands raised in it with
/// a bar of the fill colour under its words. Arrow keys move along the tabs
/// and choose as they go. Tabs too wide for their room scroll along the tray,
/// the chosen one kept in view.
///
/// ```dart
/// PixelTabBar(
///   tabs: const [PixelTab(label: Text('Today')), PixelTab(label: Text('Week'))],
///   selectedIndex: tab,
///   onChanged: (i) => setState(() => tab = i),
/// )
/// ```
///
/// {@category Navigation}
class PixelTabBar extends StatefulWidget {
  /// Tabs [tabs], [selectedIndex] chosen.
  const PixelTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The tabs.
  final List<PixelTab> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab chosen; null turns the bar off.
  final ValueChanged<int>? onChanged;

  /// Whether the tabs share the bar's width: evenly, but a longer name takes
  /// the room it needs from the others; names too long for the bar together
  /// scroll along it.
  final bool expand;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.tabStyle], for each tab in its states
  /// (chosen is `WidgetState.selected`): the bar under the chosen words
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the words
  /// (`foregroundColor`, `textStyle`), the room inside (`padding`, 6, 2,
  /// 6, 3 art pixels of its own) and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `padding`,
  /// `textStyle`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  State<PixelTabBar> createState() => _PixelTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('selectedIndex', selectedIndex));
  }
}

class _PixelTabBarState extends State<PixelTabBar> {
  final ScrollController _scroll = ScrollController();
  List<GlobalKey> _keys = const [];
  double? _room;

  @override
  void didUpdateWidget(PixelTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Brings the chosen tab into view, in steps. The tray alone scrolls, the
  // least way that shows the tab and the focus brackets round it; a tab wider
  // than the tray shows its start.
  void _reveal({bool jump = false}) {
    if (!mounted || !_scroll.hasClients) return;
    final index = widget.selectedIndex;
    if (index < 0 || index >= _keys.length) return;
    final tab = _keys[index].currentContext?.findRenderObject();
    if (tab is! RenderBox) return;
    final rect = EdgeInsets.symmetric(horizontal: PixelGrid.of(context).art(3))
        .inflateRect(Offset.zero & tab.size);
    final viewport = RenderAbstractViewport.of(tab);
    final start = viewport.getOffsetToReveal(tab, 0, rect: rect).offset;
    final end = viewport.getOffsetToReveal(tab, 1, rect: rect).offset;
    final position = _scroll.position;
    final to = (end <= start ? position.pixels.clamp(end, start) : start).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (jump || PixelMotion.reducedIn(context)) {
      position.jumpTo(to);
    } else {
      position.animateTo(
        to,
        duration: PixelMotion.standard.frames(4),
        curve: const PixelSteps(4),
      );
    }
  }

  // The bar opened, or was given another width: at once.
  bool _measured(ScrollMetricsNotification note) {
    final room = note.metrics.viewportDimension;
    if (room != _room) {
      _room = room;
      _reveal(jump: true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final tabs = widget.tabs;
    final style = widget.style;
    final change = widget.onChanged;
    if (_keys.length != tabs.length) {
      _keys = [for (final _ in tabs) GlobalKey()];
    }
    Widget tab(int i) {
      final t = tabs[i];
      final on = change != null && t.enabled;
      return RawTabGroupTab<int>(
        key: _keys[i],
        value: i,
        enabled: on,
        statesController: t.statesController,
        mouseCursor: PixelStyleOf(
          [style, theme.tabStyle],
          {if (!on) WidgetState.disabled},
        ).cursor(on ? SystemMouseCursors.click : SystemMouseCursors.basic),
        builder: (context, states, _) => PixelTabSurface(
          label: t.label,
          badge: t.badge,
          states: states,
          selected: i == widget.selectedIndex,
          style: style,
        ),
      );
    }

    final room = EdgeInsets.all(grid.art(2));
    // The tabs in their tray, [least] wide or wider: past its width they
    // scroll.
    Widget tray(double least) => ClipRect(
      clipper: _TrayEnds(
        scroll: _scroll,
        edge: grid.art(1),
        direction: Directionality.of(context),
      ),
      // No scrollbar over the tabs, as Material's TabBar.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: _measured,
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: room,
            // Whole art pixels wide, so the tabs that share it stand on the
            // grid; what is left of a pixel lies past the row's end.
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: math.max(
                  0,
                  grid.floorExtent(least - room.horizontal),
                ),
              ),
              child: _TabRow(
                grid: grid,
                children: [for (var i = 0; i < tabs.length; i++) tab(i)],
              ),
            ),
          ),
        ),
      ),
    );
    return RawTabGroup<int>(
      groupValue: widget.selectedIndex,
      onChanged: change == null ? null : (i) => change(i),
      semanticLabel: widget.semanticLabel,
      child: PixelPaint(
        painter: (canvas) =>
            canvas.well(colors: theme.colors, effects: theme.effects),
        child: widget.expand
            ? LayoutBuilder(
                builder: (context, bar) =>
                    tray(bar.hasBoundedWidth ? bar.maxWidth : 0),
              )
            : tray(0),
      ),
    );
  }
}

/// Tabs side by side, an art pixel apart. Given a least width they share it
/// in whole art pixels: evenly, but a tab wider than its even share keeps its
/// own width and the others share what it leaves.
class _TabRow extends MultiChildRenderObjectWidget {
  const _TabRow({required this.grid, required super.children});

  final PixelGrid grid;

  @override
  _RenderTabRow createRenderObject(BuildContext context) =>
      _RenderTabRow(grid, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTabRow renderObject) {
    renderObject
      ..grid = grid
      ..direction = Directionality.of(context);
  }
}

class _TabRowData extends ContainerBoxParentData<RenderBox> {}

class _RenderTabRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TabRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TabRowData> {
  _RenderTabRow(this._grid, this._direction);

  PixelGrid _grid;
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double get _gap => _grid.art(1);

  double get _gaps => _gap * math.max(0, childCount - 1);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TabRowData) child.parentData = _TabRowData();
  }

  // Each tab's width in a row at least [least] wide, its gaps left out: whole
  // art pixels, an even share's odd ones spread along the row, so every edge
  // lands on the grid and a tab draws no wider than it lies.
  List<double> _widths(double least) {
    final cells = [
      for (final tab in getChildrenAsList())
        _grid.ceil(tab.getMaxIntrinsicWidth(double.infinity)),
    ];
    final open = [for (var i = 0; i < cells.length; i++) i];
    var left = _grid.floor(least);
    while (open.isNotEmpty) {
      final count = open.length;
      final wide = open.where((i) => cells[i] * count > left).toSet();
      if (wide.isEmpty) {
        for (final (k, i) in open.indexed) {
          cells[i] =
              (left * (k + 1) / count).round() - (left * k / count).round();
        }
        break;
      }
      for (final i in wide) {
        left -= cells[i];
      }
      open.removeWhere(wide.contains);
    }
    return [for (final c in cells) _grid.art(c)];
  }

  // The tabs' sizes by [measure], and the row's.
  (List<Size>, Size) _sized(BoxConstraints constraints, ChildLayouter measure) {
    final widths = _widths(constraints.minWidth - _gaps);
    final sizes = [
      for (final (i, tab) in getChildrenAsList().indexed)
        measure(
          tab,
          BoxConstraints(
            minWidth: widths[i],
            maxWidth: widths[i],
            maxHeight: constraints.maxHeight,
          ),
        ),
    ];
    return (
      sizes,
      constraints.constrain(
        Size(
          widths.fold(_gaps, (a, w) => a + w),
          sizes.fold(0, (a, s) => math.max(a, s.height)),
        ),
      ),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _sized(constraints, ChildLayoutHelper.dryLayoutChild).$2;

  @override
  void performLayout() {
    final (sizes, all) = _sized(constraints, ChildLayoutHelper.layoutChild);
    size = all;
    var at = 0.0;
    for (final (i, tab) in getChildrenAsList().indexed) {
      (tab.parentData! as _TabRowData).offset = Offset(
        _direction == TextDirection.rtl ? all.width - at - sizes[i].width : at,
        (all.height - sizes[i].height) / 2,
      );
      at += sizes[i].width + _gap;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    _gaps,
    (a, tab) => a + tab.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) => getChildrenAsList().fold(
    0,
    (a, tab) => math.max(a, tab.getMinIntrinsicHeight(width)),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => getChildrenAsList().fold(
    0,
    (a, tab) => math.max(a, tab.getMaxIntrinsicHeight(width)),
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// Cuts the tabs inside the tray's outline at an end more of them lie past;
/// open everywhere else, so the focus brackets stand whole.
class _TrayEnds extends CustomClipper<Rect> {
  _TrayEnds({required this.scroll, required this.edge, required this.direction})
    : super(reclip: scroll);

  final ScrollController scroll;
  final double edge;
  final TextDirection direction;

  static const double _open = 1e4;

  @override
  Rect getClip(Size size) {
    var before = -_open;
    var after = -_open;
    if (scroll.hasClients && scroll.position.hasContentDimensions) {
      if (scroll.position.extentBefore > 0) before = edge;
      if (scroll.position.extentAfter > 0) after = edge;
    }
    return EdgeInsetsDirectional.fromSTEB(
      before,
      -_open,
      after,
      -_open,
    ).resolve(direction).deflateRect(Offset.zero & size);
  }

  // A new build may have changed how far the tabs run.
  @override
  bool shouldReclip(_TrayEnds oldClipper) => true;
}
