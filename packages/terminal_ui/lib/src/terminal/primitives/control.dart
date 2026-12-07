/// What every Terminal control shares: a target of whole cells at the
/// look's minimum, and the press and focus that move in springs.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../grid.dart';
import 'face_align.dart';
import '../theme.dart';
import 'box.dart';
import 'spring.dart';

/// The same as [termMinTapTargetSize].
@Deprecated(
  'Use termMinTapTargetSize. This was deprecated in terminal_ui 4.1.0.',
)
Size termTapFloor(BuildContext context) => termMinTapTargetSize(context);

/// The minimum tap target where [context] stands: Terminal's own (two lines for a
/// finger, one for a pointer) rounded up to whole cells and lines, so a
/// target padded to it still ends on the lattice; an app's tap areas
/// ([TermThemeData.tapTargets]) as given.
Size termMinTapTargetSize(BuildContext context) {
  final floor = RawTapTargets.of(context).sizeOn();
  return TermTheme.of(context).tapTargets == null
      ? context.termGrid.ceil(floor)
      : floor;
}

/// Lays a control's surface out at the minimum tap target ([termMinTapTargetSize]): Terminal's
/// own rounded up to whole cells and lines, an app's as given.
class TermTapTarget extends StatelessWidget {
  /// [child] at the minimum tap target size, placed by [alignment].
  const TermTapTarget({
    super.key,
    this.alignment = AlignmentDirectional.center,
    this.size,
    required this.child,
  });

  /// A larger target an app asks for (its style's `tapTargetSize`): each
  /// side at least the minimum, never under it.
  final Size? size;

  /// Where the surface stands in its target.
  final AlignmentGeometry alignment;

  /// The surface.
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

/// Builds a surface with how far its press and its keyboard focus have come,
/// each 0 to 1 on Terminal's springs: a press fills in quickly, the
/// cursor comes with a short glide (cut under Reduce Motion).
class TermStateSprings extends StatelessWidget {
  /// Springs for [pressed] and [focused].
  const TermStateSprings({
    super.key,
    required this.pressed,
    required this.focused,
    required this.builder,
  });

  /// Whether the control is held down.
  final bool pressed;

  /// Whether the keyboard's focus is on it.
  final bool focused;

  /// Builds the surface with the press (`press`) and the focus (`focus`).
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

/// How wide a cursor that is not a block draws: a bar's width, an
/// underline's height, an outline's line. Two lines' widths, never under two
/// pixels.
double termCursorMarkWidth(TermThemeData theme, TermGrid grid) =>
    math.max(2, termStrokeWidth(theme, grid) * 2);

/// One line's stroke at [grid]: the theme's width grown with the text.
double termStrokeWidth(TermThemeData theme, TermGrid grid) =>
    theme.strokeWidth * grid.fontSize / theme.grid.fontSize;

/// The same as [termCursorTextColor].
@Deprecated(
  'Use termCursorTextColor. This was deprecated in terminal_ui 4.1.0.',
)
Color termCursorInk(
  TermThemeData theme,
  Color rest,
  double focus, {
  bool hollow = false,
}) => termCursorTextColor(theme, rest, focus, hollow: hollow);

/// The text's colour as the keyboard's focus comes ([focus], 0 to 1): from
/// [rest] towards the text colour text takes on the cursor's accent, or on a part
/// the cursor hollows ([hollow]: one in inverse video already, its fill
/// cleared) towards the accent on the background.
Color termCursorTextColor(
  TermThemeData theme,
  Color rest,
  double focus, {
  bool hollow = false,
}) => theme.cursor.shape != TermCursorShape.block
    ? rest
    : Color.lerp(
        rest,
        hollow ? theme.cursorColor : theme.onAccent,
        focus.clamp(0, 1),
      )!;

/// The keyboard's focus as Terminal marks it, on cells with no brackets of
/// their own: the cursor ([TermCursorPainter]), a block of the accent over
/// [child]'s cells with a pair of brackets cut out of its end cells, the
/// text in [textColorOf]. [hollow] for cells in inverse video already: the
/// cursor takes their end cells, and their fill is the part's to clear.
class TermCursorCells extends StatelessWidget {
  /// [child]'s cells under the cursor by [focus].
  const TermCursorCells({
    super.key,
    required this.focus,
    this.hollow = false,
    required this.child,
  });

  /// How far the keyboard's focus has come, 0 to 1.
  final double focus;

  /// Whether the cells are in inverse video already.
  final bool hollow;

  /// The cells.
  final Widget child;

  /// The same as [textColorOf].
  @Deprecated('Use textColorOf. This was deprecated in terminal_ui 4.1.0.')
  static Color inkOf(
    BuildContext context,
    Color rest,
    double focus, {
    bool hollow = false,
  }) => textColorOf(context, rest, focus, hollow: hollow);

  /// The text's colour at [rest] under the cursor, [focus] of the way in.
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
              color: theme.cursorColor,
              knockout: theme.onAccent,
              stroke: termStrokeWidth(theme, grid),
              hollow: hollow,
            ),
      child: child,
    );
  }
}

/// The keyboard's focus on text with no cells of their own round them (a
/// link, a heading, a crumb): the cursor, a block of the accent behind
/// [child] reaching [reach] cells past it on either side (into the spaces
/// round it), the text in [termCursorTextColor]. A press fills the text alone,
/// so the two never read as one.
class TermCursorSpan extends StatelessWidget {
  /// [child] under the cursor by [focus].
  const TermCursorSpan({
    super.key,
    required this.focus,
    this.reach = 0.5,
    required this.child,
  });

  /// How far the keyboard's focus has come, 0 to 1.
  final double focus;

  /// How far past the text the block reaches, in cells.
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
      child: child,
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
