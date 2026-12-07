/// The cursor: [TermCursor], its [TermCursorShape], its blink and its colour.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How the cursor marks its cell: a block over it (Terminal's own), a bar at its start, a line under it, or its
/// outline.
enum TermCursorShape {
  /// A block over the cell; the text on it turns to the background's colour.
  block,

  /// A bar at the start of the cell.
  bar,

  /// A line under the cell.
  underline,

  /// The cell's outline.
  outline,
}

/// The cursor every field's caret, a prompt's caret and the keyboard's focus on a control are drawn as: its [shape],
/// its [blink] (or [steady]) and its [color].
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(cursor: TermCursor.bar);
/// const steadyUnderline = TermCursor(shape: TermCursorShape.underline, steady: true);
/// ```
@immutable
class TermCursor with Diagnosticable {
  /// A cursor of your own.
  const TermCursor({
    this.shape = TermCursorShape.block,
    this.blink,
    this.steady = false,
    this.color,
  });

  /// A blinking block: Terminal's own.
  static const block = TermCursor();

  /// A blinking bar.
  static const bar = TermCursor(shape: TermCursorShape.bar);

  /// A blinking line under the cell.
  static const underline = TermCursor(shape: TermCursorShape.underline);

  /// A blinking outline.
  static const outline = TermCursor(shape: TermCursorShape.outline);

  /// How it marks its cell.
  final TermCursorShape shape;

  /// Half its blink: on for this long, then off for as long; null, Terminal's own (half a second in a field, 530 ms
  /// after a prompt).
  final Duration? blink;

  /// Whether it stays on rather than blinking. Under Reduce Motion it stays on whatever this says.
  final bool steady;

  /// Its colour; null, the theme's accent.
  final Color? color;

  /// A copy with the given fields replaced.
  TermCursor copyWith({
    TermCursorShape? shape,
    Duration? blink,
    bool? steady,
    Color? color,
  }) => TermCursor(
    shape: shape ?? this.shape,
    blink: blink ?? this.blink,
    steady: steady ?? this.steady,
    color: color ?? this.color,
  );

  @override
  bool operator ==(Object other) =>
      other is TermCursor &&
      other.shape == shape &&
      other.blink == blink &&
      other.steady == steady &&
      other.color == color;

  @override
  int get hashCode => Object.hash(shape, blink, steady, color);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<TermCursorShape>(
          'shape',
          shape,
          defaultValue: TermCursorShape.block,
        ),
      )
      ..add(DiagnosticsProperty<Duration>('blink', blink, defaultValue: null))
      ..add(FlagProperty('steady', value: steady, ifTrue: 'steady'))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// Paints [shape]'s mark over [rect] with [paint]: the whole of it, a bar [width] wide at its start ([rtl]: its end),
/// a line [width] high under it, or its outline [width] wide.
void termPaintCursorShape(
  Canvas canvas,
  Rect rect,
  TermCursorShape shape,
  Paint paint, {
  required double width,
  bool rtl = false,
}) {
  switch (shape) {
    case TermCursorShape.block:
      canvas.drawRect(rect, paint);
    case TermCursorShape.bar:
      canvas.drawRect(
        rtl
            ? Rect.fromLTRB(
                rect.right - width,
                rect.top,
                rect.right,
                rect.bottom,
              )
            : Rect.fromLTWH(rect.left, rect.top, width, rect.height),
        paint,
      );
    case TermCursorShape.underline:
      canvas.drawRect(
        Rect.fromLTRB(rect.left, rect.bottom - width, rect.right, rect.bottom),
        paint,
      );
    case TermCursorShape.outline:
      canvas.drawRect(
        rect.deflate(width / 2),
        Paint()
          ..color = paint.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
  }
}
