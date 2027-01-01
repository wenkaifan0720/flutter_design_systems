/// What all controls share: the size to press, the press and the focus.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../device.dart';
import '../grid.dart';
import 'face_align.dart';
import '../theme.dart';
import 'box.dart';
import 'spring.dart';

/// The background of a tag whose text is [ink].
Color termTagGround(Color ink, Color ground) =>
    Color.alphaBlend(ink.withValues(alpha: 0.18), ground);

/// The background of a tag without a meaning.
Color termNeutralTagGround(Color rule, Color ground) =>
    Color.alphaBlend(rule.withValues(alpha: 0.45), ground);

/// Whether the components at [context] have the sizes for a finger: by the
/// [TermThemeData.device] of the theme, or else by what the page is used with.
bool termForFingers(BuildContext context) =>
    switch (TermTheme.of(context).device) {
      TermDevice.mobile => true,
      TermDevice.desktop => false,
      null => RawTapTargets.of(context).inputOn() == RawInput.touch,
    };

/// The least size that can be pressed at [context], in whole cells and lines.
///
/// An app's own [TermThemeData.tapTargets] are taken as they are.
Size termMinTapTargetSize(BuildContext context) {
  final floor = RawTapTargets.of(context).sizeOn();
  return TermTheme.of(context).tapTargets == null
      ? context.termGrid.ceil(floor)
      : floor;
}

/// Gives a control the least size that can be pressed ([termMinTapTargetSize]).
class TermTapTarget extends StatelessWidget {
  /// Puts [child] into the size that can be pressed.
  const TermTapTarget({
    super.key,
    this.alignment = AlignmentDirectional.center,
    this.size,
    required this.child,
  });

  /// A larger size that can be pressed. It is never below the least one.
  final Size? size;

  /// Where the control is in that size.
  final AlignmentGeometry alignment;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final floor = termMinTapTargetSize(context);
    final asked = size;
    return RawTapTargetPadding(
      minSize: asked == null
          ? floor
          : Size(
              math.max(floor.width, asked.width),
              math.max(floor.height, asked.height),
            ),
      // Centred, as its caller left it, unless a row puts it on its line.
      alignment: alignment == AlignmentDirectional.center
          ? TermTapTargetAlign.maybeOf(context) ?? alignment
          : alignment,
      child: child,
    );
  }
}

/// Builds a control with how far its press and its focus have arrived.
class TermStateSprings extends StatelessWidget {
  /// Animates [pressed] and [focused].
  const TermStateSprings({
    super.key,
    required this.pressed,
    required this.focused,
    required this.builder,
  });

  /// Whether it is pressed.
  final bool pressed;

  /// Whether it has the focus.
  final bool focused;

  /// Builds the control with `press` and `focus`, each from 0 to 1.
  final Widget Function(BuildContext context, double press, double focus)
  builder;

  @override
  Widget build(BuildContext context) => TermSpring(
    target: pressed ? 1 : 0,
    token: context.termTheme.motion.press,
    builder: (context, press, _) => TermSpring(
      target: focused ? 1 : 0,
      token: context.termTheme.motion.move,
      spatial: true,
      focus: true,
      builder: (context, focus, _) => builder(context, press, focus),
    ),
  );
}

/// The width of a focus that is a line and not a block.
double termCursorMarkWidth(TermThemeData theme, TermGrid grid) =>
    math.max(2, termStrokeWidth(theme, grid) * 2);

/// The width of a line on [grid]. It grows with the device's text size.
double termStrokeWidth(TermThemeData theme, TermGrid grid) =>
    theme.strokeWidth * grid.fontSize / theme.grid.fontSize;

/// The colour of a text while the focus arrives, so that it can always be read.
///
/// Set [hollow] for a control that has a background already.
Color termCursorTextColor(
  TermThemeData theme,
  Color rest,
  double focus, {
  bool hollow = false,
}) => theme.cursor.shape != TermCursorShape.block
    ? rest
    : RawPalette.lerpForeground(
        rest,
        hollow ? theme.cursorColor : theme.onAccent,
        focus,
        onA: hollow ? theme.foreground : theme.cursorColor.withValues(alpha: 0),
        onB: hollow ? theme.background : theme.cursorColor,
        page: theme.background,
      );

/// 0 until the text has the colour that it has on the focus ([termCursorTextColor]), and then 1.
double termCursorTurned(TermThemeData theme, double focus, {Color? block}) {
  final ground = block ?? theme.cursorColor;
  final ink = RawPalette.lerpForeground(
    theme.foreground,
    theme.onAccent,
    focus,
    onA: ground.withValues(alpha: 0),
    onB: ground,
    page: theme.background,
  );
  return ink == theme.foreground ? 0 : 1;
}

/// The colour of a text on a background that arrives, so that it can always be read.
Color termInverseTextColor(
  TermThemeData theme,
  Color rest,
  double amount, {
  Color? fill,
  Color? from,
}) {
  final to = fill ?? theme.foreground;
  return RawPalette.lerpForeground(
    rest,
    theme.background,
    amount,
    onA: from ?? to.withValues(alpha: 0),
    onB: to,
    page: theme.background,
  );
}

/// 0 until the text has the colour that it has on the background ([termInverseTextColor]), and then 1.
double termInverseTurned(TermThemeData theme, double amount, {Color? from}) =>
    termInverseTextColor(theme, theme.foreground, amount, from: from) ==
        theme.foreground
    ? 0
    : 1;

// The themes under the block of the cursor already worked out
// ([termUnderCursor]), each with the block's colour.
final _underCursor = Expando<(Color, TermThemeData)>();

/// [theme] for what is on the focus: all its colours are the one that can be read there.
TermThemeData termUnderCursor(
  TermThemeData theme,
  double focus, {
  Color? block,
  bool fills = false,
}) {
  if (focus <= 0) return theme;
  if (!fills && theme.cursor.shape != TermCursorShape.block) return theme;
  final ground = block ?? theme.cursorColor;
  if (focus < 1 && termCursorTurned(theme, focus, block: ground) == 0) {
    return theme;
  }
  var under = switch (_underCursor[theme]) {
    (final on, final under) when on == ground => under,
    _ => null,
  };
  if (under == null) {
    final ink = theme.onAccent;
    under = theme.copyWith(
      palette: theme.palette.copyWith(
        black: ink,
        red: ink,
        green: ink,
        yellow: ink,
        blue: ink,
        magenta: ink,
        cyan: ink,
        white: ink,
        brightBlack: ink,
        brightRed: ink,
        brightGreen: ink,
        brightYellow: ink,
        brightBlue: ink,
        brightMagenta: ink,
        brightCyan: ink,
        brightWhite: ink,
      ),
      foreground: ink,
      background: ground,
      surface: ground,
      dim: ink,
      dimOnShade: ink,
      dimOnFill: ink,
      rule: ink,
      accent: ink,
      onAccent: ground,
      success: ink,
      danger: ink,
      warning: ink,
      info: ink,
    );
    _underCursor[theme] = (ground, under);
  }
  return under;
}

/// The background [fill] while the focus arrives.
Color termCursorFill(TermThemeData theme, Color fill, double focus) =>
    theme.cursor.shape != TermCursorShape.block
    ? fill
    : fill.withValues(alpha: fill.a * (1 - focus.clamp(0, 1)));

/// The colour of the focus, on a control with a background or without one.
Color termCursorColorOn(TermThemeData theme, {required bool filled}) =>
    filled && theme.cursor.shape != TermCursorShape.block
    ? theme.background
    : theme.cursorColor;

/// Shows the focus on a control without brackets.
class TermCursorCells extends StatelessWidget {
  /// Shows the focus on [child].
  const TermCursorCells({
    super.key,
    required this.focus,
    this.hollow = false,
    required this.child,
  });

  /// How far the focus has arrived, from 0 to 1.
  final double focus;

  /// Whether the control has a background already.
  final bool hollow;

  /// The control.
  final Widget child;

  /// The colour of a text that is [rest] without the focus.
  static Color textColorOf(
    BuildContext context,
    Color rest,
    double focus, {
    bool hollow = false,
  }) => termCursorTextColor(TermTheme.of(context), rest, focus, hollow: hollow);

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    return CustomPaint(
      painter: focus <= 0
          ? null
          : TermCursorPainter(
              shape: theme.cursor.shape,
              brackets: theme.brackets.cell,
              glyphStyle: theme.textStyle,
              grid: grid,
              amount: focus,
              color: termCursorColorOn(theme, filled: hollow),
              knockout: theme.onAccent,
              stroke: termStrokeWidth(theme, grid),
              hollow: hollow,
            ),
      child: child,
    );
  }
}

/// Shows the focus on a text, such as a link.
class TermCursorSpan extends StatelessWidget {
  /// Shows the focus on [child].
  const TermCursorSpan({
    super.key,
    required this.focus,
    this.reach = 0.5,
    required this.child,
  });

  /// How far the focus has arrived, from 0 to 1.
  final double focus;

  /// How far it goes beyond the text, in cells.
  final double reach;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    // The same tree at rest and under the cursor, so the words keep their
    // state as it comes and goes.
    return CustomPaint(
      painter: focus <= 0
          ? null
          : _SpanCursor(
              amount: focus,
              color: theme.cursorColor,
              reach: grid.cellWidth * reach,
              shape: theme.cursor.shape,
              width: termCursorMarkWidth(theme, grid),
              rtl: Directionality.maybeOf(context) == TextDirection.rtl,
            ),
      child: TermTheme(data: termUnderCursor(theme, focus), child: child),
    );
  }
}

class _SpanCursor extends CustomPainter {
  const _SpanCursor({
    required this.amount,
    required this.color,
    required this.reach,
    required this.shape,
    required this.width,
    required this.rtl,
  });

  final double amount;
  final Color color;
  final double reach;
  final TermCursorShape shape;
  final double width;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final a = amount.clamp(0.0, 1.0);
    if (a <= 0) return;
    termPaintCursorShape(
      canvas,
      Rect.fromLTRB(-reach, 0, size.width + reach, size.height),
      shape,
      Paint()..color = color.withValues(alpha: color.a * a),
      width: width,
      rtl: rtl,
    );
  }

  @override
  bool shouldRepaint(_SpanCursor old) =>
      old.amount != amount ||
      old.color != color ||
      old.reach != reach ||
      old.shape != shape ||
      old.width != width ||
      old.rtl != rtl;
}
