import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

/// A line round controls that belong together, with a [label] in it.
///
/// A group box inside another one has a single line.
///
/// ```dart
/// MacOs9GroupBox(
///   label: const Text('Key Repeat'),
///   child: Column(children: choices),
/// )
/// ```
///
/// {@category Containers}
class MacOs9GroupBox extends StatelessWidget {
  /// A line round [child].
  const MacOs9GroupBox({
    super.key,
    this.label,
    this.padding,
    this.style,
    required this.child,
  });

  /// What the controls are for: a [Text], or a control that switches them on,
  /// such as a [MacOs9Checkbox].
  final Widget? label;

  /// The space round [child], from the label down; null leaves 10 pixels at the
  /// sides and below, and 6 below the label.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [MacOs9ThemeData.groupBoxStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOs9Style? style;

  /// The controls.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.groupBoxStyle], const {});
    final words = look.text(theme.textTheme.body);
    final label = this.label;
    final child = MacOs9WindowScope.inner(context, child: this.child);
    final inner =
        context.dependOnInheritedWidgetOfExactType<_InGroup>() != null;
    return _InGroup(
      child: _GroupLayout(
        grid: MacOs9Grid.of(context),
        textDirection: Directionality.of(context),
        times: macOs9TimesOf(context, words),
        surface: look.backgroundColor,
        line: c.shades[8],
        light: inner ? null : c.shades[15],
        label: label == null
            ? null
            : macOs9Label(
                label,
                style: words,
                color:
                    look.foregroundColor ??
                    (MacOs9WindowScope.isActiveOf(context)
                        ? c.text
                        : c.disabledText),
              ),
        child: padding == null
            ? macOs9Padding(
                context,
                child,
                start: 10,
                top: label == null ? 10 : 6,
                end: 10,
                bottom: 10,
              )
            : Padding(padding: padding!, child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

enum _Part { label, child }

// The line with the label in it, and the child below.
class _GroupLayout
    extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _GroupLayout({
    required this.grid,
    required this.textDirection,
    required this.times,
    required this.surface,
    required this.line,
    required this.light,
    required this.label,
    required this.child,
  });

  final MacOs9Grid grid;
  final TextDirection textDirection;
  final int times;
  final Color? surface;
  final Color line;
  final Color? light;
  final Widget? label;
  final Widget child;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget? childForSlot(_Part slot) => switch (slot) {
    _Part.label => label,
    _Part.child => child,
  };

  @override
  _RenderGroup createRenderObject(BuildContext context) => _RenderGroup(this);

  @override
  void updateRenderObject(BuildContext context, _RenderGroup renderObject) =>
      renderObject.look = this;
}

class _RenderGroup extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  _RenderGroup(this._look);

  _GroupLayout _look;
  set look(_GroupLayout value) {
    final moves =
        value.grid != _look.grid ||
        value.textDirection != _look.textDirection ||
        value.times != _look.times;
    _look = value;
    moves ? markNeedsLayout() : markNeedsPaint();
  }

  RenderBox? get _label => childForSlot(_Part.label);
  RenderBox get _child => childForSlot(_Part.child)!;
  MacOs9Grid get _grid => _look.grid;

  @override
  Iterable<RenderBox> get children => [?_label, ?childForSlot(_Part.child)];

  // The label begins 12 pixels from the start.
  double get _start => _grid.size(12);

  BoxConstraints _labelRoom(double width) =>
      BoxConstraints(maxWidth: math.max(0, width - 2 * _start));

  // Where the line is at the top under a label [high] pixels high: a pixel above
  // the foot of its letters.
  int _top(double high) =>
      high == 0 ? 0 : _grid.round(high) ~/ 2 + 3 * _look.times;

  // Where the child begins. A label that is higher than its letters, such as a
  // checkbox for a finger, already has room below.
  double _under(double high) => high == 0
      ? 0
      : math.max(0, (_grid.round(high) + 16 * _look.times) ~/ 2) * _grid.unit;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _child.getMinIntrinsicWidth(double.infinity),
    _labelWidth(_label?.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _child.getMaxIntrinsicWidth(double.infinity),
    _labelWidth(_label?.getMaxIntrinsicWidth(double.infinity)),
  );

  double _labelWidth(double? own) => own == null ? 0 : own + 2 * _start;

  double _intrinsic(double width, double Function(RenderBox, double) of) {
    final label = _label;
    final high = label == null
        ? 0.0
        : of(label, math.max(0, width - 2 * _start));
    return _under(high) + of(_child, width);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsic(width, (box, width) => box.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsic(width, (box, width) => box.getMaxIntrinsicHeight(width));

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) lay,
  ) {
    final label = _label == null
        ? Size.zero
        : lay(_label!, _labelRoom(constraints.maxWidth));
    final under = _under(label.height);
    final inner = constraints
        .deflate(EdgeInsets.only(top: under))
        .enforce(
          BoxConstraints(
            minWidth: math.min(
              constraints.maxWidth,
              label.isEmpty ? 0 : label.width + 2 * _start,
            ),
            maxWidth: constraints.maxWidth,
          ),
        );
    final child = lay(_child, inner);
    return constraints.constrain(
      Size(
        _grid.ceilExtent(child.width),
        _grid.ceilExtent(child.height + under),
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _lay(constraints, ChildLayoutHelper.layoutChild);
    final label = _label;
    (_child.parentData! as BoxParentData).offset = Offset(
      0,
      _under(label?.size.height ?? 0),
    );
    if (label == null) return;
    (label.parentData! as BoxParentData).offset = Offset(
      _look.textDirection == TextDirection.ltr
          ? _start
          : size.width - _start - label.size.width,
      0,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    _frame(
      MacOs9Canvas(
        context.canvas,
        offset + _grid.snap(global),
        _grid,
        width: _grid.round(size.width),
        height: _grid.round(size.height),
        textDirection: _look.textDirection,
      ),
    );
    for (final box in children) {
      context.paintChild(
        box,
        offset + (box.parentData! as BoxParentData).offset,
      );
    }
  }

  // The line, and the light one inside it at the top and the start, and outside
  // it at the end and the foot.
  void _frame(MacOs9Canvas canvas) {
    final light = _look.light, line = _look.line, surface = _look.surface;
    final label = _label;
    final top = _top(label?.size.height ?? 0);
    final gap = label == null ? 0 : _grid.round(label.size.width) + 6;
    final w = canvas.width - (light == null ? 0 : 1);
    final h = canvas.height - top - (light == null ? 0 : 1);
    void across(int y, int from, int to, Color color) {
      if (gap == 0) return canvas.rect(from, y, to - from, 1, color);
      canvas
        ..rect(from, y, 9 - from, 1, color)
        ..rect(9 + gap, y, to - 9 - gap, 1, color);
    }

    if (surface != null) canvas.rect(0, top, w, h, surface);
    across(top, 0, w, line);
    canvas
      ..rect(0, top + 1, 1, h - 1, line)
      ..rect(w - 1, top + 1, 1, h - 1, line)
      ..rect(1, top + h - 1, w - 2, 1, line);
    if (light == null) return;
    across(top + 1, 1, w - 1, light);
    canvas
      ..rect(1, top + 2, 1, h - 3, light)
      ..rect(w, top + 1, 1, h, light)
      ..rect(1, top + h, w - 1, 1, light);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final box in children) {
      final hit = result.addWithPaintOffset(
        offset: (box.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, position) => box.hitTest(result, position: position),
      );
      if (hit) return true;
    }
    return false;
  }
}

class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  @override
  bool updateShouldNotify(_InGroup oldWidget) => false;
}
