import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';

/// A tab of a [Win95Tabs].
///
/// {@category Containers}
@immutable
class Win95Tab {
  /// A tab with [label].
  const Win95Tab({
    required this.label,
    this.semanticLabel,
    this.enabled = true,
  });

  /// The label.
  final String label;

  /// The name for a screen reader, in place of the label.
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Pages behind each other, with a row of tabs above them.
///
/// Build the page for [selectedIndex] in [child]. Tabs that don't fit in one
/// row stand in several, the one that is chosen in the lowest. Ctrl and Tab go
/// to the next page from anywhere in it.
///
/// ```dart
/// Win95Tabs(
///   tabs: const [Win95Tab(label: 'General'), Win95Tab(label: 'Sound')],
///   selectedIndex: page,
///   onChanged: (index) => setState(() => page = index),
///   child: pages[page],
/// )
/// ```
///
/// {@category Containers}
class Win95Tabs extends StatefulWidget {
  /// Tabs above the page [child].
  const Win95Tabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    this.child,
  });

  /// The tabs, in order.
  final List<Win95Tab> tabs;

  /// The index of the chosen tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the tabs and the page, over [Win95ThemeData.tabStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final Win95Style? style;

  /// The page of the chosen tab, on a raised surface that is as wide as there
  /// is room; null shows the tabs alone.
  final Widget? child;

  @override
  State<Win95Tabs> createState() => _Win95TabsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('tabs', tabs.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95TabsState extends State<Win95Tabs> {
  final List<FocusNode> _nodes = [];
  final FocusNode _frame = FocusNode(
        debugLabel: 'Win95Tabs',
        canRequestFocus: false,
        skipTraversal: true,
      ),
      _page = FocusNode(
        debugLabel: 'Win95Tabs page',
        canRequestFocus: false,
        skipTraversal: true,
      );

  @override
  void didUpdateWidget(Win95Tabs old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex == widget.selectedIndex || !_frame.hasFocus) return;
    // What had the focus may have gone with its page: the tab takes it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chosen = widget.selectedIndex;
      if (!mounted || _page.hasFocus || chosen >= _nodes.length) return;
      _nodes[chosen].requestFocus();
    });
  }

  @override
  void dispose() {
    for (final node in [..._nodes, _frame, _page]) {
      node.dispose();
    }
    super.dispose();
  }

  // The mouse gives the focus to a tab that is chosen already.
  void _pressed(PointerDownEvent event, int index) {
    if (event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryButton ||
        index != widget.selectedIndex) {
      return;
    }
    // After this event, in which a text field lets go of the focus.
    scheduleMicrotask(() {
      if (mounted) _nodes[index].requestFocus();
    });
  }

  void _go(int by) {
    final Win95Tabs(:tabs, :selectedIndex, :onChanged) = widget;
    for (var i = 1; i <= tabs.length; i++) {
      final to = (selectedIndex + by * i) % tabs.length;
      if (!tabs[to].enabled) continue;
      if (to != selectedIndex) onChanged?.call(to);
      return;
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    if (event is KeyUpEvent || !keys.isControlPressed || keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final isTab = key == LogicalKeyboardKey.tab;
    if (isTab || key == LogicalKeyboardKey.pageDown) {
      _go(isTab && keys.isShiftPressed ? -1 : 1);
    } else if (key == LogicalKeyboardKey.pageUp) {
      _go(-1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final Win95Tabs(:tabs, :selectedIndex, :onChanged, :style) = widget;
    while (_nodes.length < tabs.length) {
      _nodes.add(FocusNode(debugLabel: 'Win95Tab ${_nodes.length}'));
    }
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [style, theme.tabStyle];
    final page = widget.child;
    final face = Win95StyleOf(layers, const {}).backgroundColor ?? c.face;
    return Focus(
      focusNode: _frame,
      includeSemantics: false,
      onKeyEvent: _key,
      child: _TabsFrame(
        unit: grid.unit,
        tabs: RawTabGroup<int>(
          groupValue: selectedIndex,
          onChanged: onChanged,
          semanticLabel: widget.semanticLabel,
          child: Win95DotOrigin(
            control: context,
            child: _TabRows(
              unit: grid.unit,
              chosen: selectedIndex,
              textDirection: Directionality.of(context),
              children: [
                for (final (index, tab) in tabs.indexed)
                  Listener(
                    onPointerDown: (event) => _pressed(event, index),
                    child: RawTabGroupTab<int>(
                      value: index,
                      focusNode: _nodes[index],
                      order: index,
                      enabled: tab.enabled,
                      mouseCursor: win95Cursor(layers),
                      builder: (context, states, _) => _TabFace(
                        tab: tab,
                        node: _nodes[index],
                        states: states,
                        layers: layers,
                        hasPage: page != null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        page: page == null
            ? null
            : Semantics(
                container: true,
                explicitChildNodes: true,
                child: Win95Paint(
                  painter: (canvas) => canvas
                    ..rect(0, 0, canvas.width, canvas.height, face)
                    ..edge(Win95Edge.button, c),
                  child: Padding(
                    padding: EdgeInsets.all(grid.size(2)),
                    child: Focus(
                      focusNode: _page,
                      includeSemantics: false,
                      child: page,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

// One tab. The chosen one is drawn larger than its box: two pixels to each side
// and up, and one down, over the line of the page.
class _TabFace extends StatelessWidget {
  const _TabFace({
    required this.tab,
    required this.node,
    required this.states,
    required this.layers,
    required this.hasPage,
  });

  final Win95Tab tab;
  final FocusNode node;
  final Set<WidgetState> states;
  final List<Win95Style?> layers;
  final bool hasPage;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf(layers, states);
    final chosen = states.contains(WidgetState.selected);
    final touched = Win95Theme.isTouched(context);
    // With a finger the chosen one is bold. Each has room for that already.
    final bold = look.text(theme.textTheme.title);
    final words = touched && chosen ? bold : look.text(theme.textTheme.body);
    final line = win95LineOf(context, words);
    final least = touched
        ? 24 + win95WidthOf(context, Win95AccessText(tab.label).label, bold)
        : 42;
    final disabled = states.contains(WidgetState.disabled) && !chosen;
    final height = win95RowHeight(context, 5 + line);
    final above = (height - line + 1) ~/ 2;
    final face = look.backgroundColor ?? c.face;
    final name = tab.semanticLabel;
    final label = win95Label(
      context,
      name == null
          ? Text(tab.label)
          : Semantics(
              label: name,
              excludeSemantics: true,
              child: Win95AccessText(tab.label),
            ),
      style: words,
      color: disabled ? c.disabledText : look.foregroundColor ?? c.text,
      alignment: touched ? Alignment.topCenter : AlignmentDirectional.topStart,
    );
    return Win95Paint(
      minSize: (least, height),
      repaint: node,
      painter: (canvas) {
        final more = chosen ? 2 : 0;
        final x = -more, y = -more;
        final w = canvas.width + 2 * more, h = canvas.height + (chosen ? 3 : 0);
        canvas
          ..rect(x, y + 2, w, h - 2, face)
          ..rect(x + 2, y, w - 4, h, face)
          ..rect(x + 2, y, w - 4, 1, c.light)
          ..rect(x + 1, y + 1, 1, 1, c.light)
          ..rect(x, y + 2, 1, h - 2, c.light)
          ..rect(x + 2, y + 1, w - 4, 1, c.innerLight)
          ..rect(x + 1, y + 2, 1, h - 2, c.innerLight)
          ..rect(x + w - 2, y + 1, 1, 1, c.darkShadow)
          ..rect(x + w - 1, y + 2, 1, h - 2, c.darkShadow)
          ..rect(x + w - 2, y + 2, 1, h - 2, c.shadow);
        if (chosen && hasPage) {
          // The light inside the page's edge ends at the tab, but for the
          // corner.
          final from = math.max(0, 2 - canvas.column - x);
          canvas.rect(x + from, y + h, w - from, 1, face);
        }
        // After a click, too; with a finger nothing shows it.
        if (node.hasPrimaryFocus &&
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional) {
          canvas.dots(x + 3, y + 3, w - 6, h - 5, c.text);
        }
      },
      child: win95Padding(
        context,
        label,
        start: 6,
        top: chosen ? above - 2 : above,
        end: 6,
        bottom: height - line - above,
      ),
    );
  }
}

class _TabRowData extends ContainerBoxParentData<RenderBox> {}

// Puts the tabs in as many rows as they need, 2 pixels from each side. In
// several rows they fill the width, and the row of the chosen one is the lowest.
class _TabRows extends MultiChildRenderObjectWidget {
  const _TabRows({
    required this.unit,
    required this.chosen,
    required this.textDirection,
    required super.children,
  });

  final double unit;
  final int chosen;
  final TextDirection textDirection;

  @override
  _RenderTabRows createRenderObject(BuildContext context) =>
      _RenderTabRows(this);

  @override
  void updateRenderObject(BuildContext context, _RenderTabRows renderObject) =>
      renderObject.rows = this;
}

class _RenderTabRows extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TabRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TabRowData> {
  _RenderTabRows(this._rows);

  _TabRows _rows;
  set rows(_TabRows value) {
    _rows = value;
    markNeedsLayout();
  }

  double get _edge => 2 * _rows.unit;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TabRowData) child.parentData = _TabRowData();
  }

  // The tabs of each row, from the highest to the lowest, for a row that is at
  // most [room] wide.
  List<List<int>> _split(List<double> widths, double room) {
    final rows = <List<int>>[];
    var used = double.infinity;
    for (final (i, width) in widths.indexed) {
      if (rows.isEmpty || used + width > room + 0.01) {
        rows.add([]);
        used = 0;
      }
      rows.last.add(i);
      used += width;
    }
    final own = rows.indexWhere((row) => row.contains(_rows.chosen));
    if (own >= 0) rows.add(rows.removeAt(own));
    return rows;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _edge * 2 +
      getChildrenAsList().fold(
        0,
        (most, tab) => math.max(most, tab.getMinIntrinsicWidth(height)),
      );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _edge * 2 +
      getChildrenAsList().fold(
        0,
        (sum, tab) => sum + tab.getMaxIntrinsicWidth(height),
      );

  double _heightFor(double width) {
    final tabs = getChildrenAsList();
    if (tabs.isEmpty) return 0;
    final rows = _split([
      for (final tab in tabs) tab.getMaxIntrinsicWidth(double.infinity),
    ], width - 2 * _edge);
    return _edge + rows.length * tabs.first.getMaxIntrinsicHeight(width);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.hasBoundedWidth
          ? constraints.maxWidth
          : computeMaxIntrinsicWidth(double.infinity),
      _heightFor(constraints.maxWidth),
    ),
  );

  @override
  void performLayout() {
    final tabs = getChildrenAsList();
    for (final tab in tabs) {
      tab.layout(
        BoxConstraints(maxWidth: math.max(0, constraints.maxWidth - 2 * _edge)),
        parentUsesSize: true,
      );
    }
    final widths = [for (final tab in tabs) tab.size.width];
    final rows = _split(widths, constraints.maxWidth - 2 * _edge);
    final sum = widths.fold<double>(0, (sum, width) => sum + width);
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : sum + 2 * _edge;
    var top = _edge;
    for (final row in rows) {
      final unit = _rows.unit;
      final used = row.fold<double>(0, (sum, i) => sum + widths[i]);
      final more = rows.length == 1
          ? 0
          : ((width - 2 * _edge - used) / unit + 0.01).floor();
      var left = _edge, height = 0.0;
      for (final (place, i) in row.indexed) {
        final tab = tabs[i];
        if (more > 0) {
          final share =
              more ~/ row.length + (place < more % row.length ? 1 : 0);
          tab.layout(
            BoxConstraints.tightFor(width: widths[i] + share * unit),
            parentUsesSize: true,
          );
        }
        (tab.parentData! as _TabRowData).offset = Offset(
          _rows.textDirection == TextDirection.rtl
              ? width - left - tab.size.width
              : left,
          top,
        );
        left += tab.size.width;
        height = math.max(height, tab.size.height);
      }
      top += height;
    }
    size = constraints.constrain(Size(width, top));
  }

  // From the highest row down, the chosen tab last: it lies over the others.
  List<RenderBox> get _painted {
    final tabs = getChildrenAsList();
    final chosen = _rows.chosen;
    double topOf(int i) => (tabs[i].parentData! as _TabRowData).offset.dy;
    final order =
        [
          for (var i = 0; i < tabs.length; i++)
            if (i != chosen) i,
        ]..sort((a, b) {
          final rows = topOf(a).compareTo(topOf(b));
          return rows == 0 ? a - b : rows;
        });
    return [
      for (final i in order) tabs[i],
      if (chosen >= 0 && chosen < tabs.length) tabs[chosen],
    ];
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final tab in _painted) {
      context.paintChild(tab, offset + (tab.parentData! as _TabRowData).offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

enum _TabsSlot { page, tabs }

// The tabs above the page. They are painted after it, since the chosen one lies
// over its upper line.
class _TabsFrame
    extends SlottedMultiChildRenderObjectWidget<_TabsSlot, RenderBox> {
  const _TabsFrame({
    required this.unit,
    required this.tabs,
    required this.page,
  });

  final double unit;
  final Widget tabs;
  final Widget? page;

  @override
  Iterable<_TabsSlot> get slots => _TabsSlot.values;

  @override
  Widget? childForSlot(_TabsSlot slot) => switch (slot) {
    _TabsSlot.page => page,
    _TabsSlot.tabs => tabs,
  };

  @override
  _RenderTabsFrame createRenderObject(BuildContext context) =>
      _RenderTabsFrame();
}

class _RenderTabsFrame extends RenderBox
    with SlottedContainerRenderObjectMixin<_TabsSlot, RenderBox> {
  RenderBox get _tabs => childForSlot(_TabsSlot.tabs)!;
  RenderBox? get _page => childForSlot(_TabsSlot.page);

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _tabs.getMinIntrinsicWidth(double.infinity),
    _page?.getMinIntrinsicWidth(double.infinity) ?? 0,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _tabs.getMaxIntrinsicWidth(double.infinity),
    _page?.getMaxIntrinsicWidth(double.infinity) ?? 0,
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tabs.getMinIntrinsicHeight(width) +
      (_page?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tabs.getMaxIntrinsicHeight(width) +
      (_page?.getMaxIntrinsicHeight(width) ?? 0);

  BoxConstraints _pageConstraints(Size tabs) => BoxConstraints(
    minWidth: constraints.hasBoundedWidth ? constraints.maxWidth : tabs.width,
    maxWidth: constraints.maxWidth,
    minHeight: math.max(0, constraints.minHeight - tabs.height),
    maxHeight: math.max(0, constraints.maxHeight - tabs.height),
  );

  @override
  void performLayout() {
    final tabs = _tabs, page = _page;
    tabs.layout(constraints.loosen(), parentUsesSize: true);
    if (page == null) {
      size = constraints.constrain(tabs.size);
      return;
    }
    page.layout(_pageConstraints(tabs.size), parentUsesSize: true);
    (page.parentData! as BoxParentData).offset = Offset(0, tabs.size.height);
    size = constraints.constrain(
      Size(
        math.max(tabs.size.width, page.size.width),
        tabs.size.height + page.size.height,
      ),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_page case final page?) {
      context.paintChild(
        page,
        offset + (page.parentData! as BoxParentData).offset,
      );
    }
    context.paintChild(_tabs, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_tabs, ?_page]) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }

  // A screen reader comes to the tabs first.
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    visitor(_tabs);
    if (_page case final page?) visitor(page);
  }
}
