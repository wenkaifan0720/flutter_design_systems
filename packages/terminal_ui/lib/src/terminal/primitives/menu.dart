/// The rows of menus, and the brackets around controls.
library;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'danger_mark.dart';
import 'menu_marks.dart';
import 'on_ink.dart';
import 'reveal.dart';

import '../cursor.dart';
import '../style.dart';
import 'style_slots.dart';
import '../theme.dart';
import 'words.dart';
import 'box.dart';
import 'control.dart';

/// A row of a menu or a list.
class TermMenuRow extends StatelessWidget {
  /// A row with [label].
  const TermMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.leading,
    this.trailing,
    this.checked,
    this.danger = false,
    this.lines,
    this.style,
  });

  /// Its style, over [TermComponentThemes.menu]. `backgroundColor` is that of
  /// the chosen or pressed row.
  ///
  /// Doesn't use `sideColor` and `alignment`. Also uses `iconSize`.
  final TermStyle? style;

  /// Its label.
  final Widget label;

  /// Its states, such as selected, pressed or disabled.
  final Set<WidgetState> states;

  /// The icon before its label.
  final Widget? leading;

  /// A text at its end, such as a shortcut.
  final String? trailing;

  /// Whether it is the chosen one; null for a row that isn't a choice.
  final bool? checked;

  /// Whether it deletes something: it is red.
  final bool danger;

  /// The number of lines; null takes one, and two for a finger.
  final int? lines;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final disabled = states.contains(WidgetState.disabled);
    final chosen =
        !disabled && (checked == true || states.contains(WidgetState.selected));
    final pressed = !disabled && states.contains(WidgetState.pressed);
    // The chosen row, and a row being pressed: the bar.
    final lit = chosen || pressed;
    // Where the keys or the pointer are: the accent, never a bar of its own;
    // the keys add the cursor, so the pointer's row and the keys' never read
    // as one mark. Under the pointer, the chosen row's bar takes the accent.
    // In a menu the pointer moves the keys' row, so there is one current
    // row, once shown; while the pointer moved it last it has the pointer's
    // mark, and a key puts the cursor on it.
    // The pointer's row has the focus too, though a finger's press (it
    // opened the menu) left the focus unshown.
    final marks = TermMenuMarks.shownOf(context);
    final pointerLed = TermMenuMarks.pointerLedOf(context) ?? false;
    final focus = marks == null ? null : Focus.maybeOf(context);
    final keys =
        !disabled &&
        (marks ?? true) &&
        (states.contains(WidgetState.focused) ||
            (states.contains(WidgetState.hovered) &&
                focus != null &&
                focus is! FocusScopeNode &&
                focus.hasPrimaryFocus));
    final pointer =
        !disabled &&
        (marks == null ? states.contains(WidgetState.hovered) : keys);
    final here = keys || pointer;
    final own = RawStyleOf([style, theme.components.menu], states);
    final ink = danger ? theme.danger : own.foregroundColor ?? theme.foreground;
    // A press shows as the press, the cursor stepping aside for it. The
    // cursor jumps from row to row as a terminal's does: a glide would
    // leave two rows lit as it moves, and a menu has one current row.
    final row = Builder(
      builder: (context) {
        final cursor = keys && !pressed && !pointerLed ? 1.0 : 0.0;
        final hollow = chosen;
        Color onCursor(Color rest) =>
            termCursorTextColor(theme, rest, cursor, hollow: hollow);
        final words = disabled
            ? theme.rule
            : lit
            ? onCursor(theme.background)
            : onCursor(here && !danger ? theme.accent : ink);
        final bar = !lit
            ? const Color(0x00000000)
            : pointer && !danger && (!keys || pointerLed)
            ? theme.accent
            : own.backgroundColor ?? ink;
        // In a framed menu, the frame's corners less the inset, and no line
        // of the menu's own round each row.
        final nest = termNestOf(context, style, states);
        // What the row's signs stand on: the bar, but where the keys' cursor
        // clears it; else the cursor's own block.
        final block = cursor > 0 && theme.cursor.shape == TermCursorShape.block;
        final under = lit
            ? (hollow && block ? null : bar)
            : block
            ? theme.cursorColor
            : null;
        return termBackgroundAs(
          nest == null
              ? termOutlineOf(own)
              : termNested(nest.outline!, nest.inset),
          nest == null ? termSideGiven(own) : null,
          hollow ? termCursorFill(theme, bar, cursor) : bar,
          TermCursorCells(
            focus: cursor,
            hollow: hollow,
            // In inverse video with the words, as in a list's row.
            child: TermTheme(
              data: under == null ? theme : termInverseOf(theme, under),
              child: _rowCells(context, theme, own, words, lit, onCursor),
            ),
          ),
        );
      },
    );
    if (marks == null || disabled) return row;
    return MouseRegion(
      // A move, not a row coming up under a resting pointer, nor a finger's
      // hover: the web sends one as a finger lifts, and no exit follows it.
      onHover: (event) {
        if (event.kind == PointerDeviceKind.touch) return;
        final node = Focus.maybeOf(context);
        if (node != null && node is! FocusScopeNode && !node.hasPrimaryFocus) {
          node.requestFocus();
        }
        TermMenuMarks.point(context);
      },
      child: row,
    );
  }

  Widget _rowCells(
    BuildContext context,
    TermThemeData theme,
    RawStyleOf own,
    Color words,
    bool lit,
    Color Function(Color rest) onCursor,
  ) {
    final text = theme.textStyle.merge(own.textStyle);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final touch = termForFingers(context);
    return SizedBox(
      // A row's height: a line (two under a finger), or the app's size; it
      // spans the menu's width.
      height: termControlSize(
        own,
        Size(0, grid.lineHeight * (lines ?? (touch ? 2 : 1))),
      ).height,
      child: Padding(
        padding:
            own.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.symmetric(horizontal: cw),
        child: Row(
          children: [
            if (checked != null)
              SizedBox(
                width: grid.cols(2),
                child: ExcludeSemantics(
                  child: Text(
                    checked! ? '•' : ' ',
                    style: text.copyWith(color: words),
                  ),
                ),
              ),
            if (leading != null || danger) ...[
              ExcludeSemantics(
                child: termLabel(
                  context,
                  leading ?? Text(context.termGlyphs.cross),
                  maxLines: 1,
                  softWrap: false,
                  style: text.copyWith(color: words),
                  iconSize: own.iconSize,
                ),
              ),
              SizedBox(width: cw),
            ],
            Expanded(
              child: termLabel(
                context,
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: text.copyWith(color: words),
                iconSize: own.iconSize,
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: grid.cols(2)),
              ExcludeSemantics(
                child: Text(
                  trailing!,
                  style: text.copyWith(
                    color: onCursor(lit ? theme.background : theme.dim),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens a menu from its button, with a short animation.
class TermMenuReveal extends StatelessWidget {
  /// Opens [child] with [info].
  const TermMenuReveal({super.key, required this.info, required this.child});

  /// Where the menu is and how far it has opened.
  final RawPopoverInfo info;

  /// The menu.
  final Widget child;

  @override
  Widget build(BuildContext context) => TermReveal(
    presence: info.animation,
    above: info.side == RawPopoverSide.above,
    child: child,
  );
}

/// A pair of brackets around several controls, such as those of a toggle group.
class TermBracketBand extends StatelessWidget {
  /// Brackets around [child].
  const TermBracketBand({
    super.key,
    required this.child,
    this.focus = 0,
    this.edge,
    this.style,
  });

  /// The style of the group; null takes Terminal's brackets.
  final RawStyleOf? style;

  /// The colour of the brackets; null takes the theme's.
  final Color? edge;

  /// What is between the brackets.
  final Widget child;

  /// How far the focus has arrived, from 0 to 1.
  final double focus;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = style;
    final outline = own == null ? null : termOutlineOf(own);
    final line = own == null
        ? (color: edge ?? theme.rule, width: termStrokeWidth(theme, grid))
        : termSideOf(own, edge ?? theme.rule, termStrokeWidth(theme, grid));
    final direction = Directionality.of(context);
    // An app's outline stands in the brackets' cells: the cells run to its
    // line's inner edge, half the line in from the band's.
    final padding = EdgeInsetsDirectional.symmetric(
      horizontal: outline == null ? grid.cellWidth : line.width / 2,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: SizedBox(
              // An app's outline: round the band's whole height.
              height: outline == null ? grid.lineHeight : double.infinity,
              width: double.infinity,
              child: CustomPaint(
                painter: TermBracketPainter(
                  brackets: theme.brackets.button,
                  glyphStyle: theme.textStyle,
                  cursorShape: theme.cursor.shape,
                  grid: grid,
                  color: line.color,
                  stroke: line.width,
                  cursor: focus,
                  cursorColor: theme.cursorColor,
                  knockout: theme.onAccent,
                  hollow: true,
                  // The chosen end cell fills beside the bracket: its stem
                  // stands at the outer third, clear of the fill.
                  stemAt: outline == null ? 0.3 : 0,
                  spansHeight: outline != null,
                  outline: outline,
                  textDirection: direction,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: outline == null
              ? child
              // The chosen end's fill: inside the line, its corner the
              // band's less the half line, so the two keep one centre.
              : ClipRect(
                  clipper: _InsideLine(line.width / 2),
                  child: ClipPath(
                    clipper: ShapeBorderClipper(
                      shape: termNested(outline, line.width / 2),
                      textDirection: direction,
                    ),
                    child: child,
                  ),
                ),
        ),
      ],
    );
  }
}

// The band's outline, in its cells' box: their fills stop at it.
class _InsideLine extends CustomClipper<Rect> {
  const _InsideLine(this.by);

  final double by;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, by, size.width, size.height - by);

  @override
  bool shouldReclip(_InsideLine oldClipper) => oldClipper.by != by;
}

/// An option between brackets, such as in a toggle group.
class TermCellLabel extends StatelessWidget {
  /// An option called [label].
  const TermCellLabel({
    super.key,
    required this.label,
    required this.on,
    required this.enabled,
    required this.press,
    required this.focus,
    this.padCols = 1,
    this.fill,
    this.foreground,
    this.style,
  });

  /// The option's style.
  final RawStyleOf? style;

  /// The background of a chosen option; null takes the text colour.
  final Color? fill;

  /// The colour of its text; null takes the theme's.
  final Color? foreground;

  /// Its label.
  final Widget label;

  /// Whether it is chosen.
  final bool on;

  /// Whether it can be used.
  final bool enabled;

  /// How far the press has arrived, from 0 to 1.
  final double press;

  /// How far the focus has arrived, from 0 to 1.
  final double focus;

  /// The space on each side of the label, in cells.
  final int padCols;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final ink = fill ?? theme.foreground;
    final rest = foreground ?? theme.foreground;
    final cursor = enabled ? focus : 0.0;
    final ground = !enabled
        ? (on ? theme.rule.withValues(alpha: 0.4) : null)
        : on
        ? termCursorFill(theme, ink, cursor)
        : press > 0
        ? rest.withValues(alpha: 0.3 * press)
        : null;
    final words = !enabled
        ? theme.rule
        : termCursorTextColor(
            theme,
            on ? theme.background : rest,
            cursor,
            hollow: on,
          );
    final own = style;
    final sized = own != null && termSizes(own);
    final face = SizedBox(
      height: sized ? null : grid.lineHeight,
      child: Padding(
        padding:
            style?.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.symmetric(horizontal: grid.cols(padCols)),
        child: Center(
          widthFactor: 1,
          heightFactor: sized ? 1 : null,
          child: termLabel(
            context,
            label,
            maxLines: 1,
            softWrap: false,
            style: theme.textStyle
                .merge(style?.textStyle)
                .copyWith(color: words),
            iconSize: style?.iconSize,
          ),
        ),
      ),
    );
    return ColoredBox(
      color: ground ?? const Color(0x00000000),
      child: TermCursorCells(
        focus: cursor,
        hollow: on,
        child: sized
            ? termSized(own, face, alignment: AlignmentDirectional.center)
            : face,
      ),
    );
  }
}

/// What a button looks like: a label between brackets.
class TermBracketLabel extends StatelessWidget {
  /// A button called [label].
  const TermBracketLabel({
    super.key,
    required this.label,
    required this.enabled,
    required this.press,
    required this.focus,
    this.filled = false,
    this.padCols = 2,
    this.danger = false,
    this.fill,
    this.foreground,
    this.edge,
    this.textStyle,
    this.style,
  });

  /// The button's style.
  final RawStyleOf? style;

  /// The background between the brackets; null takes the theme's.
  final Color? fill;

  /// The colour of the label; null takes the theme's.
  final Color? foreground;

  /// The colour of the brackets; null takes the theme's.
  final Color? edge;

  /// The text style of the label.
  final TextStyle? textStyle;

  /// The label.
  final Widget label;

  /// Whether it can be used.
  final bool enabled;

  /// How far the press has arrived, from 0 to 1.
  final double press;

  /// How far the focus has arrived, from 0 to 1.
  final double focus;

  /// Whether it has the accent colour as its background.
  final bool filled;

  /// The space on each side of the label, in cells.
  final int padCols;

  /// Whether it deletes something: it is red.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final ink = danger ? theme.danger : theme.accent;
    final Color words;
    final Color brackets;
    final Color? ground;
    final double amount;
    if (!enabled) {
      words = theme.rule;
      brackets = theme.rule.withValues(alpha: 0.6);
      ground = filled ? theme.rule.withValues(alpha: 0.35) : null;
      amount = 1;
    } else if (filled) {
      ground = Color.lerp(fill ?? ink, theme.foreground, press * 0.4);
      amount = 1;
      words = termCursorTextColor(
        theme,
        foreground ?? theme.onAccent,
        focus,
        hollow: true,
      );
      brackets = edge ?? fill ?? ink;
    } else if (fill != null) {
      // An app's ground under the words at rest, as a style's fill is; a
      // press deepens it.
      final base = danger ? theme.danger : theme.foreground;
      ground = Color.lerp(fill, theme.foreground, press * 0.4);
      amount = 1;
      words = termCursorTextColor(theme, foreground ?? base, focus);
      brackets = edge ?? theme.rule;
    } else {
      final base = danger ? theme.danger : theme.foreground;
      ground = base;
      amount = press;
      words = termCursorTextColor(
        theme,
        termInverseTextColor(theme, foreground ?? base, press, fill: ground),
        focus,
      );
      brackets = edge ?? theme.rule;
    }
    final own = style;
    final sized = own != null && termSizes(own);
    final line = own == null
        ? (color: brackets, width: termStrokeWidth(theme, grid))
        : termSideOf(own, brackets, termStrokeWidth(theme, grid));
    final face = CustomPaint(
      painter: TermBracketPainter(
        brackets: theme.brackets.button,
        glyphStyle: theme.textStyle,
        cursorShape: theme.cursor.shape,
        grid: grid,
        color: line.color,
        stroke: line.width,
        fill: ground,
        fillAmount: amount,
        cursor: enabled ? focus : 0,
        cursorColor: theme.cursorColor,
        knockout: theme.onAccent,
        hollow: filled,
        spansHeight: sized,
        outline: own == null ? null : termOutlineOf(own),
        textDirection: Directionality.of(context),
      ),
      child: SizedBox(
        height: sized ? null : grid.lineHeight,
        child: Padding(
          padding:
              style?.padding(Directionality.of(context)) ??
              EdgeInsetsDirectional.symmetric(horizontal: grid.cols(padCols)),
          child: Align(
            alignment: style?.alignment ?? Alignment.center,
            widthFactor: 1,
            heightFactor: sized ? 1 : null,
            child: TermDangerMarked(
              marked: danger,
              style: theme.textStyle.merge(textStyle).copyWith(color: words),
              child: termLabel(
                context,
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.merge(textStyle).copyWith(color: words),
                iconSize: style?.iconSize,
              ),
            ),
          ),
        ),
      ),
    );
    return sized ? termConstrained(own, face) : face;
  }
}
