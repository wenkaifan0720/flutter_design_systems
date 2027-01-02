import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../paint/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';

/// A tab of a [MacOsXTabs].
///
/// {@category Containers}
@immutable
class MacOsXTab {
  /// A tab with [label].
  const MacOsXTab({required this.label, this.enabled = true});

  /// The label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Pages behind each other, with a row of tabs above them, in the middle.
///
/// Build the page for [selectedIndex] in [child]. Tabs that don't fit in one
/// row become a pop-up button. Leave 10 pixels free round it, for the shadow of
/// the page.
///
/// ```dart
/// MacOsXTabs(
///   tabs: const [MacOsXTab(label: 'General'), MacOsXTab(label: 'Sound')],
///   selectedIndex: page,
///   onChanged: (index) => setState(() => page = index),
///   child: pages[page],
/// )
/// ```
///
/// {@category Containers}
class MacOsXTabs extends StatelessWidget {
  /// Tabs above the page [child].
  const MacOsXTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The tabs, in order.
  final List<MacOsXTab> tabs;

  /// The index of the chosen tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the tabs and the page, over [MacOsXThemeData.tabsStyle].
  ///
  /// Uses only `backgroundColor`, for the page, `foregroundColor`,
  /// `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  /// The page of the chosen tab, as wide as there is room.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.tabsStyle];
    final look = RawStyleOf(layers, const {});
    final words = theme.textTheme.body.merge(look.textStyle);
    final scale = macOsXScaleOf(context, words);
    final height = (23 * scale).roundToDouble();
    final widths = [
      for (final tab in tabs)
        macOsXWidthOf(context, tab.label, words) + (22 * scale).roundToDouble(),
    ];
    final across = widths.fold(0.0, (sum, width) => sum + width);
    final chosen = selectedIndex >= 0 && selectedIndex < tabs.length
        ? selectedIndex
        : null;
    final starts = [
      for (var i = 0; i < tabs.length; i++)
        widths.take(i).fold(0.0, (sum, width) => sum + width),
    ];

    Widget tab(int index) => PositionedDirectional(
      key: ValueKey(index),
      start: starts[index],
      width: widths[index],
      height: height,
      child: RawTabGroupTab<int>(
        value: index,
        order: index,
        enabled: tabs[index].enabled,
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) => _TabFace(
          label: tabs[index].label,
          isLast: index == tabs.length - 1,
          scale: scale,
          states: states,
          layers: layers,
        ),
      ),
    );

    Widget row() => Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        width: across,
        height: height,
        child: RawTabGroup<int>(
          groupValue: selectedIndex,
          onChanged: onChanged,
          semanticLabel: semanticLabel,
          // The chosen tab lies over its neighbours.
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < tabs.length; i++)
                if (i != chosen) tab(i),
              if (chosen != null) tab(chosen),
            ],
          ),
        ),
      ),
    );
    Widget popUp() => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(
        child: MacOsXSelect<int>(
          value: chosen,
          onChanged: onChanged,
          semanticLabel: semanticLabel,
          items: [
            for (final (index, tab) in tabs.indexed)
              MacOsXSelectItem(
                value: index,
                label: tab.label,
                enabled: tab.enabled,
              ),
          ],
        ),
      ),
    );
    final popUpHeight = math.max(
      21 * scale,
      RawTapTargets.of(context).sizeOn().height,
    );
    final ground = look.backgroundColor;
    return _TabsFrame(
      tabs: _RowOr(
        row: Size(across, height),
        other: Size(
          widths.fold(0.0, math.max) + 40 * scale,
          popUpHeight.ceilToDouble() + 8,
        ),
        builder: (context, constraints) =>
            constraints.maxWidth + 0.01 >= across ? row() : popUp(),
      ),
      page: Semantics(
        container: true,
        explicitChildNodes: true,
        child: MacOsXPaint(
          painter: _paintPage,
          child: Padding(
            padding: const EdgeInsets.only(top: 7),
            child: MacOsXStripes(
              colors: ground == null ? c.page : [ground],
              child: MacOsXPaint(
                painter: (canvas) {
                  final width = canvas.size.width;
                  canvas
                    ..rect(0, 0, width, 1, const Color(0x3D000000))
                    ..rect(0, 1, width, 1, const Color(0x10000000))
                    ..rect(0, canvas.size.height - 1, width, 1, c.separator);
                },
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .294, down: 3.8, soft: 1.94, radius: 6.7),
    (alpha: .406, down: 0, soft: 2.34, radius: 6.7),
  ]);

  // The blue bar that the tabs stand on, from the top.
  static const List<Color> _bar = [
    Color(0xFF0C55B0),
    Color(0xFFA6C4E5),
    Color(0xFFB7D2EE),
    Color(0xFF79AEED),
    Color(0xFF99CDFF),
    Color(0xFFBAF0FF),
    Color(0xFF666666),
  ];

  static void _paintPage(MacOsXCanvas canvas) {
    final MacOsXCanvas(size: Size(:width, :height)) = canvas;
    canvas.canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(-30, 0, width + 30, height + 30),
        doAntiAlias: false,
      );
    canvas.shadow(0, 0, width, height, _shadow);
    canvas.canvas.restore();
    canvas
      ..rect(0, -2, width, 1, const Color(0x11000000))
      ..rect(0, -1, width, 1, const Color(0x24000000))
      ..rows(0, 0, width, [for (final color in _bar) canvas.lit(color)]);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('tabs', tabs.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

// One tab. The chosen one goes on into the bar below.
class _TabFace extends StatelessWidget {
  const _TabFace({
    required this.label,
    required this.isLast,
    required this.scale,
    required this.states,
    required this.layers,
  });

  final String label;
  final bool isLast;
  final double scale;
  final Set<WidgetState> states;
  final List<MacOsXStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final look = RawStyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final chosen = states.contains(WidgetState.selected);
    final words = theme.textTheme.body.merge(look.textStyle);
    return MacOsXPaint(
      painter: (canvas) {
        final MacOsXCanvas(size: Size(:width, :height)) = canvas;
        final gel = chosen
            ? MacOsXGels.tabChosen
            : states.contains(WidgetState.pressed)
            ? MacOsXGels.tabPressed
            : MacOsXGels.tab;
        canvas.gel(
          0,
          0,
          // Neighbours share a line.
          chosen || !isLast ? width : width + 1,
          chosen ? height + 1 : height,
          MacOsXGelLook(gel, scale: scale, cut: true),
        );
        if (chosen) {
          canvas.rect(
            1,
            height,
            width - 2,
            1,
            canvas.lit(const Color(0xFFCCF8FF)),
          );
        }
        if (states.contains(WidgetState.focused)) {
          final line = macOsXLineOf(context, words);
          canvas.ring(
            8 * scale,
            (height - line) / 2 + scale,
            width - 16 * scale,
            line,
            MacOsXRing(theme.colors.focus, radius: 3 * scale, scale: scale),
          );
        }
      },
      child: Padding(
        // The words stand 6 pixels above the bar.
        padding: EdgeInsets.only(top: scale),
        child: Center(
          child: macOsXLabel(
            Text(label),
            style: words,
            color: macOsXInk(
              look.foregroundColor ?? theme.colors.text,
              disabled: disabled,
            ),
          ),
        ),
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

// The tabs above the page, both as wide as there is room. The chosen tab reaches
// over the page, and is drawn after it.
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
    for (final child in [_page, _tabs]) {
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
