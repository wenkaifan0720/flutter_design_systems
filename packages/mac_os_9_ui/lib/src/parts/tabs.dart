import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';
import 'window_scope.dart';

/// A tab of a [MacOs9Tabs].
///
/// {@category Containers}
@immutable
class MacOs9Tab {
  /// A tab with [label].
  const MacOs9Tab({required this.label, this.enabled = true});

  /// The label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Pages behind each other, with a row of tabs above them.
///
/// Build the page for [selectedIndex] in [child]. Tabs that don't fit in one
/// row become a pop-up button.
///
/// ```dart
/// MacOs9Tabs(
///   tabs: const [MacOs9Tab(label: 'General'), MacOs9Tab(label: 'Sound')],
///   selectedIndex: page,
///   onChanged: (index) => setState(() => page = index),
///   child: pages[page],
/// )
/// ```
///
/// {@category Containers}
class MacOs9Tabs extends StatelessWidget {
  /// Tabs above the page [child].
  const MacOs9Tabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The tabs, in order.
  final List<MacOs9Tab> tabs;

  /// The index of the chosen tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the tabs and the page, over [MacOs9ThemeData.tabsStyle].
  ///
  /// Uses only `backgroundColor`, for the page and its tab, `foregroundColor`,
  /// `textStyle` and `mouseCursor`.
  final MacOs9Style? style;

  /// The page of the chosen tab, as wide as there is room.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final layers = [style, theme.tabsStyle];
    final look = MacOs9StyleOf(layers, const {});
    final face = look.backgroundColor ?? c.page;
    final words = look.text(theme.textTheme.body);
    final line = macOs9LineOf(context, words);
    final shape = _Shape(macOs9RowHeight(context, line + 5));
    final widths = [
      for (final tab in tabs)
        macOs9WidthOf(context, tab.label, words) + shape.start + shape.end,
    ];
    final across = widths.fold(2 * _margin, (sum, width) => sum + width);
    final (above, below) = macOs9RoomAbout(context, line, 2, 2);
    final popUpHeight = macOs9RowHeight(context, above + line + below);

    void edge(MacOs9Canvas canvas, [int? x, int w = 0]) {
      final s = c.shades;
      final end = canvas.width, y = canvas.height - 3;
      canvas
        ..rect(0, y, end, 1, s[0])
        ..rect(0, y + 1, 1, 2, s[0])
        ..rect(1, y + 1, end - 3, 1, s[12])
        ..rect(1, y + 2, 1, 1, s[12])
        ..rect(2, y + 2, end - 5, 1, s[15])
        ..rect(end - 3, y + 2, 1, 1, s[14])
        ..rect(end - 2, y + 1, 1, 1, s[13])
        ..rect(end - 2, y + 2, 1, 1, s[9])
        ..rect(end - 1, y + 1, 1, 2, s[0]);
      // The chosen tab opens into the page.
      if (x == null) return;
      canvas
        ..rect(x + 1, y, 1, 1, s[12])
        ..rect(x + 2, y, 1, 1, s[15])
        ..rect(x + 3, y, w - 6, 1, face)
        ..rect(x + w - 3, y, 1, 1, s[13])
        ..rect(x + w - 2, y, 1, 1, s[11])
        ..rect(x + 2, y + 1, w - 4, 1, face)
        ..rect(x + 1, y + 2, w - 2, 1, face);
    }

    final chosen = selectedIndex >= 0 && selectedIndex < tabs.length
        ? selectedIndex
        : null;
    Widget row() => MacOs9Paint(
      painter: (canvas) => chosen == null
          ? edge(canvas)
          : edge(
              canvas,
              widths.take(chosen).fold(_margin, (sum, width) => sum! + width),
              widths[chosen],
            ),
      child: macOs9Padding(
        context,
        RawTabGroup<int>(
          groupValue: selectedIndex,
          onChanged: onChanged,
          semanticLabel: semanticLabel,
          child: MacOs9Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, tab) in tabs.indexed)
                SizedBox(
                  width: grid.size(widths[index]),
                  height: grid.size(shape.height),
                  child: RawTabGroupTab<int>(
                    value: index,
                    order: index,
                    enabled: tab.enabled,
                    mouseCursor: macOs9Cursor(layers),
                    builder: (context, states, _) => _TabFace(
                      tab: tab,
                      shape: shape,
                      line: line,
                      states: states,
                      layers: layers,
                      face: face,
                    ),
                  ),
                ),
            ],
          ),
        ),
        start: _margin,
        end: _margin,
        bottom: 3,
      ),
    );
    Widget popUp() => MacOs9Paint(
      painter: edge,
      child: macOs9Padding(
        context,
        SizedBox(
          height: grid.size(popUpHeight),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: MacOs9Select<int>(
              value: chosen,
              onChanged: onChanged,
              semanticLabel: semanticLabel,
              items: [
                for (final (index, tab) in tabs.indexed)
                  MacOs9SelectItem(
                    value: index,
                    label: tab.label,
                    enabled: tab.enabled,
                  ),
              ],
            ),
          ),
        ),
        start: _margin,
        end: _margin,
        bottom: 3 + 4,
      ),
    );
    return _TabsFrame(
      tabs: _RowOr(
        row: Size(grid.size(across), grid.size(shape.height + 3)),
        other: Size(
          grid.size(widths.fold(0, math.max) + 2 * _margin + 2 * line),
          grid.size(popUpHeight + 4 + 3),
        ),
        builder: (context, constraints) =>
            constraints.maxWidth + 0.01 >= grid.size(across) ? row() : popUp(),
      ),
      page: Semantics(
        container: true,
        explicitChildNodes: true,
        child: MacOs9Paint(
          painter: (canvas) {
            final s = c.shades;
            final w = canvas.width, h = canvas.height;
            canvas
              ..rect(0, 0, w, h, face)
              ..rect(0, 0, 1, h, s[0])
              ..rect(w - 1, 0, 1, h, s[0])
              ..rect(0, h - 1, w, 1, s[0])
              ..rect(1, 0, 1, h - 2, s[12])
              ..rect(2, 0, 1, h - 3, s[15])
              ..rect(1, h - 2, 1, 1, s[13])
              ..rect(w - 3, 0, 1, h - 3, s[11])
              ..rect(3, h - 3, w - 5, 1, s[11])
              ..rect(w - 2, 0, 1, h - 1, s[9])
              ..rect(2, h - 2, w - 3, 1, s[9]);
          },
          child: macOs9Padding(
            context,
            MacOs9WindowScope.inner(context, child: child),
            start: 3,
            end: 3,
            bottom: 3,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('tabs', tabs.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

// Between the side of the page and the first tab, in pixels.
const int _margin = 5;

// What a tab is drawn with: the shades of each row at its left, from the outside
// in, and at its right, from the inside out. After the top the last three rows
// repeat, each time a pixel further out. Between them lie [lines], the shades of
// the first rows, and then the face.
class _Look {
  const _Look(this.left, this.right, this.lines);

  final List<String> left, right;
  final String lines;

  static const _Look rest = _Look(
    [
      '2000',
      '20a',
      '2acd',
      '2acd',
      '0cd',
      '2ad',
      '0cd',
      '0cd',
      '2ad',
      '0cd',
      '0cd',
    ],
    [
      '0000',
      'ba00',
      'd80',
      'b43',
      'ca0',
      'b43',
      'c80',
      'ca0',
      'b43',
      'c80',
      'ca0',
    ],
    '0cdc',
  );
  static const _Look chosen = _Look(
    [
      '2000',
      '20bc',
      '2bcf',
      '2bff',
      '0cf',
      '2bf',
      '0cf',
      '0cf',
      '2bf',
      '0cf',
      '0cf',
    ],
    [
      '0000',
      'cb00',
      'fd80',
      'b42',
      'd80',
      'b42',
      'd80',
      'd80',
      'b42',
      'd80',
      'd80',
    ],
    '0cfe',
  );
  static const _Look pressed = _Look(
    [
      '2000',
      '2044',
      '2445',
      '2445',
      '045',
      '245',
      '045',
      '045',
      '245',
      '045',
      '045',
    ],
    [
      '0000',
      '4430',
      '5580',
      '6743',
      '680',
      '743',
      '680',
      '670',
      '743',
      '680',
      '670',
    ],
    '0456',
  );
}

// The outline of a tab: a round top, and sides that go out by a pixel every
// three rows.
class _Shape {
  const _Shape(this.height);

  final int height;

  // How many columns the sides take beyond those of the least tab, which is 21
  // pixels high.
  int get _more => math.max(0, (height - 21) ~/ 3);

  // The room before and after the words.
  int get start => 12 + _more;
  int get end => 11 + _more;

  static const List<int> _top = [10, 8, 7, 6, 6, 5, 5, 5];

  void paint(MacOs9Canvas canvas, MacOs9Colors c, _Look look, Color face) {
    Color shade(String letter) => c.shades[int.parse(letter, radix: 16)];
    for (var y = 0; y < height; y++) {
      final below = y - _top.length;
      final from = below < 0
          ? _top[y] + _more
          : math.max(0, 4 + _more - below ~/ 3);
      final row = below < 0 ? y : _top.length + below % 3;
      var left = look.left[row], right = look.right[row];
      // At the foot both sides are black.
      if (y == height - 1 && from == 0 && look != _Look.chosen) {
        left = '0${left.substring(1)}';
        right = '${right.substring(0, right.length - 1)}0';
      } else if (y == height - 1 && from == 0) {
        right = '${right.substring(0, right.length - 1)}0';
      }
      final w = canvas.width - 2 * from;
      canvas.rect(
        from,
        y,
        w,
        1,
        y < look.lines.length && look.lines[y] != look.lines[3]
            ? shade(look.lines[y])
            : face,
      );
      for (final (i, letter) in left.split('').indexed) {
        canvas.rect(from + i, y, 1, 1, shade(letter));
      }
      for (final (i, letter) in right.split('').indexed) {
        canvas.rect(from + w - right.length + i, y, 1, 1, shade(letter));
      }
    }
  }
}

// One tab, without the line of the page.
class _TabFace extends StatelessWidget {
  const _TabFace({
    required this.tab,
    required this.shape,
    required this.line,
    required this.states,
    required this.layers,
    required this.face,
  });

  final MacOs9Tab tab;
  final _Shape shape;
  final int line;
  final Set<WidgetState> states;
  final List<MacOs9Style?> layers;
  final Color face;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final isBack = !MacOs9WindowScope.isActiveOf(context);
    final states = macOs9Shown(context, this.states);
    final look = MacOs9StyleOf(layers, states);
    final chosen = states.contains(WidgetState.selected);
    final pressed = states.contains(WidgetState.pressed) && !chosen;
    final top = 3 + (shape.height - line - 5) ~/ 2;
    return MacOs9Paint(
      painter: (canvas) {
        shape.paint(
          canvas,
          c,
          chosen
              ? _Look.chosen
              : pressed
              ? _Look.pressed
              : _Look.rest,
          chosen ? face : c.shades[pressed ? 6 : 12],
        );
        if (states.contains(WidgetState.focused)) {
          macOs9FocusLines(
            canvas,
            shape.start - 1,
            top + 1,
            canvas.width - shape.start - shape.end + 1,
            line - 3,
            c.focus,
          );
        }
      },
      child: macOs9Padding(
        context,
        macOs9Label(
          Text(tab.label),
          style: look.text(theme.textTheme.body),
          color: states.contains(WidgetState.disabled) && (isBack || !chosen)
              ? c.disabledText
              : look.foregroundColor ?? (pressed ? c.onPressed : c.text),
        ),
        start: shape.start,
        top: top,
      ),
    );
  }
}

// Builds a row of tabs, or what stands in its place where it doesn't fit. Both
// sizes are known, so that a dialog can ask for the width.
class _RowOr extends ConstrainedLayoutBuilder<BoxConstraints> {
  const _RowOr({
    required this.row,
    required this.other,
    required super.builder,
  });

  final Size row, other;

  @override
  _RenderRowOr createRenderObject(BuildContext context) =>
      _RenderRowOr(row, other);

  @override
  void updateRenderObject(BuildContext context, _RenderRowOr renderObject) =>
      renderObject
        ..row = row
        ..other = other;
}

class _RenderRowOr extends RenderBox
    with
        RenderObjectWithChildMixin<RenderBox>,
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<BoxConstraints, RenderBox> {
  _RenderRowOr(this._row, this._other);

  Size _row, _other;

  set row(Size value) {
    if (value == _row) return;
    _row = value;
    markNeedsLayout();
  }

  set other(Size value) {
    if (value == _other) return;
    _other = value;
    markNeedsLayout();
  }

  Size _sizeFor(double width) => width + 0.01 >= _row.width ? _row : _other;

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.min(_row.width, _other.width);

  @override
  double computeMaxIntrinsicWidth(double height) => _row.width;

  @override
  double computeMinIntrinsicHeight(double width) => _sizeFor(width).height;

  @override
  double computeMaxIntrinsicHeight(double width) => _sizeFor(width).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_sizeFor(constraints.maxWidth));

  @override
  void performLayout() {
    runLayoutCallback();
    child!.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      child?.hitTest(result, position: position) ?? false;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child case final child?) context.paintChild(child, offset);
  }
}

enum _Slot { tabs, page }

// The tabs above the page, both as wide as there is room.
class _TabsFrame extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _TabsFrame({required this.tabs, required this.page});

  final Widget tabs, page;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget childForSlot(_Slot slot) => switch (slot) {
    _Slot.tabs => tabs,
    _Slot.page => page,
  };

  @override
  _RenderTabsFrame createRenderObject(BuildContext context) =>
      _RenderTabsFrame();
}

class _RenderTabsFrame extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  RenderBox get _tabs => childForSlot(_Slot.tabs)!;
  RenderBox get _page => childForSlot(_Slot.page)!;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _tabs.getMinIntrinsicWidth(double.infinity),
    _page.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _tabs.getMaxIntrinsicWidth(double.infinity),
    _page.getMaxIntrinsicWidth(double.infinity),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tabs.getMinIntrinsicHeight(width) + _page.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tabs.getMaxIntrinsicHeight(width) + _page.getMaxIntrinsicHeight(width);

  Size _sized(BoxConstraints constraints, ChildLayouter layout) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : getMaxIntrinsicWidth(double.infinity);
    final across = BoxConstraints.tightFor(width: width);
    final head = layout(_tabs, across).height;
    final page = layout(
      _page,
      across.copyWith(
        minHeight: math.max(0, constraints.minHeight - head),
        maxHeight: math.max(0, constraints.maxHeight - head),
      ),
    );
    if (layout == ChildLayoutHelper.layoutChild) {
      (_page.parentData! as BoxParentData).offset = Offset(0, head);
    }
    return constraints.constrain(Size(width, head + page.height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sized(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() =>
      size = _sized(constraints, ChildLayoutHelper.layoutChild);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_tabs, _page]) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_tabs, _page]) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
