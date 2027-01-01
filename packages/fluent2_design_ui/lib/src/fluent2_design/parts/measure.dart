/// Width limits for fields and buttons in wide windows.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The window width from which controls keep their own width.
const double fluent2RoomyFrom = 600;

/// The largest width of a stretched button, a search field or a select outside
/// a form, from [fluent2RoomyFrom].
const double fluent2ControlMax = 320;

/// The largest width of a form section.
const double fluent2FormMeasure = 560;

/// Whether the window is at least [fluent2RoomyFrom] wide.
bool fluent2Roomy(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= fluent2RoomyFrom;

/// Gives [child] the width of its [content], from 250 to [fluent2ControlMax].
/// In a narrow window it takes the width it is offered, at least 250.
Widget fluent2KeepsOwnWidth(
  BuildContext context, {
  required Widget child,
  double content = 0,
}) {
  if (!fluent2Roomy(context)) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 250),
      child: child,
    );
  }
  return Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: content.clamp(250.0, fluent2ControlMax),
      ),
      child: child,
    ),
  );
}

/// Marks a column of fields in a form, where a select, a combobox or a date
/// field is as wide as the column.
class Fluent2FormColumn extends InheritedWidget {
  /// Marks [child] as a form's column.
  const Fluent2FormColumn({super.key, required super.child});

  /// Whether [context] is in a form's column.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2FormColumn>() != null;

  @override
  bool updateShouldNotify(Fluent2FormColumn oldWidget) => false;
}

/// Marks fields side by side, where a field with tags is as high as the others.
class Fluent2FieldRow extends InheritedWidget {
  /// Marks [child] as a row of fields.
  const Fluent2FieldRow({super.key, required super.child});

  /// Whether [context] is in a row of fields.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2FieldRow>() != null;

  @override
  bool updateShouldNotify(Fluent2FieldRow oldWidget) => false;
}

/// The width of a select, a combobox or a date field: the column's in a form,
/// elsewhere as in [fluent2KeepsOwnWidth].
Widget fluent2FieldWidth(
  BuildContext context, {
  required Widget child,
  double content = 0,
}) => Fluent2FormColumn.of(context)
    ? _FieldWidth(own: content.clamp(250.0, fluent2ControlMax), child: child)
    : fluent2KeepsOwnWidth(context, content: content, child: child);

class _FieldWidth extends SingleChildRenderObjectWidget {
  const _FieldWidth({required this.own, super.child});

  final double own;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFieldWidth(own);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFieldWidth renderObject,
  ) => renderObject.own = own;
}

class _RenderFieldWidth extends RenderProxyBox {
  _RenderFieldWidth(this._own);

  double _own;
  set own(double value) {
    if (value == _own) return;
    _own = value;
    markNeedsLayout();
  }

  BoxConstraints _forChild(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints.tighten(width: constraints.maxWidth)
      : constraints.copyWith(
          minWidth: math.max(constraints.minWidth, _own),
          maxWidth: math.max(constraints.minWidth, _own),
        );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(_forChild(constraints)) ?? constraints.smallest;

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(_forChild(constraints), parentUsesSize: true);
    size = constraints.constrain(c.size);
  }
}

/// The width of the longest of [lines] in [style], at the current text size.
double fluent2TextWidth(
  BuildContext context,
  Iterable<String> lines,
  TextStyle style,
) {
  var widest = 0.0;
  final scaler = MediaQuery.textScalerOf(context);
  for (final line in lines) {
    final painter = TextPainter(
      text: TextSpan(text: line, style: style),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  return widest.ceilToDouble();
}

/// The largest text scale, up to the user's own, at which each of [lines] fits
/// on one line of [maxWidth]. Never under [least].
double fluent2FitScale(
  BuildContext context,
  Iterable<String> lines,
  TextStyle style,
  double maxWidth, {
  double least = 0,
}) {
  style = _drawn(context, style);
  final size = style.fontSize ?? 14;
  final reader = MediaQuery.textScalerOf(context).scale(size) / size;
  final widest = _widest(lines, style);
  if (widest <= 0 || !maxWidth.isFinite || maxWidth <= 0) return reader;
  final fits = maxWidth / widest;
  final floor = least < reader ? least : reader;
  return fits >= reader ? reader : (fits < floor ? floor : fits);
}

/// The largest text scale, up to the user's own, at which [text] fits into
/// [maxWidth] on [lines] lines without breaking a word. Never under [least],
/// unless a single word is wider than that.
double fluent2WrapScale(
  BuildContext context,
  String text,
  TextStyle style,
  double maxWidth, {
  int lines = 2,
  double least = 0.75,
}) {
  style = _drawn(context, style);
  final one = fluent2FitScale(context, [text], style, maxWidth, least: 1);
  final split = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  // Each word measured at the scale itself: tracking does not grow or
  // shrink with the words, so a width is not the unscaled one times scale.
  bool whole(double scale) => _widest(split, style, scale) <= maxWidth;
  bool fits(double scale) {
    if (!whole(scale)) return false;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.linear(scale),
      maxLines: lines,
    )..layout(maxWidth: maxWidth);
    final held = !painter.didExceedMaxLines;
    painter.dispose();
    return held;
  }

  if (!maxWidth.isFinite || maxWidth <= 0 || fits(one)) return one;
  var lo = least < one ? least : one;
  var hi = one;
  // Past the floor a word longer than the room is drawn smaller still,
  // as small as the room asks, rather than broken.
  if (!fits(lo)) {
    final longest = _widest(split, style);
    var word = longest > 0
        ? (maxWidth / longest * 100).floorToDouble() / 100
        : lo;
    if (word >= lo) return lo;
    while (word > 0.05 && !whole(word)) {
      word -= 0.01;
    }
    return word;
  }
  for (var i = 0; i < 8; i++) {
    final mid = (lo + hi) / 2;
    if (fits(mid)) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo;
}

/// [style] merged over the surrounding text style.
TextStyle _drawn(BuildContext context, TextStyle style) =>
    style.inherit ? DefaultTextStyle.of(context).style.merge(style) : style;

/// The width of the longest of [lines] in [style] at [scale].
double _widest(Iterable<String> lines, TextStyle style, [double scale = 1]) {
  var widest = 0.0;
  for (final line in lines) {
    final painter = TextPainter(
      text: TextSpan(text: line, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.linear(scale),
      maxLines: 1,
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  return widest;
}
