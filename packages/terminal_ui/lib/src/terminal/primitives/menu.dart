/// The surfaces several controls share: a menu's row and its reveal, a pair
/// of brackets one line tall round a row of cells, and the surfaces drawn in
/// them.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'danger_mark.dart';
import 'menu_marks.dart';
import 'reveal.dart';

import '../style.dart';
import 'style_slots.dart';
import '../theme.dart';
import 'words.dart';
import 'box.dart';
import 'control.dart';

/// A menu's row: [label] (and [trailing], a key or a count, dim at the
/// end). The chosen row ([checked], or [WidgetState.selected] in [states])
/// stands in inverse video, as a press does; under the pointer the row's
/// text takes the accent, and where the keys are the cursor stands on it
/// ([TermCursorCells]: the row in the accent, a pair of brackets cut out
/// of its end cells; on the chosen row, hollow), so neither reads as a
/// second choice. In an open menu ([TermMenuMarks] round it) one row is
/// current: the keys' row, which the pointer moves as it moves onto a row,
/// shown once the keys or the pointer have moved in a menu the pointer
/// opened. In the rule's colour when disabled. One line for a pointer, two
/// for a finger.
class TermMenuRow extends StatelessWidget {
  /// A row saying [label] in [states].
  const TermMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.trailing,
    this.checked,
    this.danger = false,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.menu]: `fill` (the
  /// chosen or pressed row's bar) and `foreground` (the text at rest).
  ///
  /// `mouseCursor` doesn't apply: a row takes no press of its own; the menu it stands in gives
  /// the pointer its cursor.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final TermStyle? style;

  /// The text.
  final Widget label;

  /// Its states: selected or pressed fill it, focused or hovered mark it.
  final Set<WidgetState> states;

  /// Dim text at the end: a key, a count.
  final String? trailing;

  /// For a choice, whether it is the one chosen (in inverse video, `•`
  /// before it); null for an action.
  final bool? checked;

  /// Whether it destroys something: in the danger colour, `✗` before the
  /// text.
  final bool danger;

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
        return termBackgroundAs(
          nest == null
              ? termOutlineOf(own)
              : termNested(nest.outline!, nest.inset),
          nest == null ? termSideGiven(own) : null,
          hollow ? bar.withValues(alpha: bar.a * (1 - cursor)) : bar,
          TermCursorCells(
            focus: cursor,
            hollow: hollow,
            child: _rowCells(context, own, words, lit, onCursor),
          ),
        );
      },
    );
    if (marks == null || disabled) return row;
    return MouseRegion(
      // A move, not a row coming up under a resting pointer.
      onHover: (_) {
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
    RawStyleOf own,
    Color words,
    bool lit,
    Color Function(Color rest) onCursor,
  ) {
    final theme = TermTheme.of(context);
    final text = theme.textStyle.merge(own.textStyle);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    return SizedBox(
      // A row's height: a line (two under a finger), or the app's size; it
      // spans the menu's width.
      height: termControlSize(
        own,
        Size(0, grid.lineHeight * (touch ? 2 : 1)),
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
            if (danger) ...[
              ExcludeSemantics(
                child: Text(
                  context.termGlyphs.cross,
                  maxLines: 1,
                  softWrap: false,
                  style: text.copyWith(color: words),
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

/// A menu opening from its anchor: revealed from the anchor's side, the
/// menu itself never moving, as wide as it is from its first frame and the
/// same tree once open.
class TermMenuReveal extends StatelessWidget {
  /// Reveals [child] by [info]'s presence.
  const TermMenuReveal({super.key, required this.info, required this.child});

  /// The overlay's place and presence.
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

/// A pair of brackets one line tall round [child], in the rule's colour, at
/// its middle line however tall the targets inside make it. Under the
/// keyboard's [focus] the cursor stands on the brackets' cells, the
/// brackets cut out of it.
class TermBracketBand extends StatelessWidget {
  /// Brackets round [child].
  const TermBracketBand({
    super.key,
    required this.child,
    this.focus = 0,
    this.edge,
    this.style,
  });

  /// The group's resolved style: its `shape`, `borderRadius` or
  /// `corners` drawn round the band in place of the brackets (the cells'
  /// fills clipped to it, so a chosen end follows the outer corner), its
  /// `side` the line. The cells read the rest.
  final RawStyleOf? style;

  /// The brackets' colour at rest; null: the rule's.
  final Color? edge;

  /// What sits in the brackets.
  final Widget child;

  /// How far the keyboard's focus has come, 0 to 1.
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

/// One choice's cells inside brackets: [label] a cell either side, in
/// inverse video when [on], the press filling in, the keyboard's focus the
/// cursor on its cells ([TermCursorCells]; on a chosen one, hollow: its end
/// cells in the accent, its fill cleared, its text in the accent).
class TermCellLabel extends StatelessWidget {
  /// A surface saying [label].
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

  /// The cell's resolved style: its `padding` (else [padCols] cells each
  /// side), `textStyle`, `iconSize` and size slots (a line tall, else).
  final RawStyleOf? style;

  /// The chosen fill; null: the text colour (inverse video).
  final Color? fill;

  /// The text at rest; null: the theme's.
  final Color? foreground;

  /// The text.
  final Widget label;

  /// Whether it is chosen.
  final bool on;

  /// Whether it can be pressed.
  final bool enabled;

  /// How far a press has come, 0 to 1.
  final double press;

  /// How far the keyboard's focus has come, 0 to 1.
  final double focus;

  /// The cells either side of the text.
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
        ? ink.withValues(alpha: ink.a * (1 - cursor))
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

/// The same as [TermCellLabel].
@Deprecated('Use TermCellLabel. This was deprecated in terminal_ui 4.1.0.')
class TermCellFace extends TermCellLabel {
  /// The same as [TermCellLabel.new].
  const TermCellFace({
    super.key,
    required super.label,
    required super.on,
    required super.enabled,
    required super.press,
    required super.focus,
    super.padCols = 1,
    super.fill,
    super.foreground,
    super.style,
  });
}

/// A button's surface: [label] in brackets one line tall, [padCols] either
/// side, filled in the accent when [filled], the press filling in, the
/// keyboard's focus the cursor over it, its brackets cut out (hollow when
/// [filled]).
class TermBracketLabel extends StatelessWidget {
  /// A surface saying [label].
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

  /// The part's resolved style, for the slots past the colours: its
  /// `shape`, `borderRadius` or `corners` in place of the brackets, its
  /// `side`, `padding` (else [padCols] cells each side), `iconSize` and
  /// size slots.
  final RawStyleOf? style;

  /// The fill between the brackets; null: the look's.
  final Color? fill;

  /// The text; null: the look's.
  final Color? foreground;

  /// The brackets; null: the look's.
  final Color? edge;

  /// The text's colour and weight.
  final TextStyle? textStyle;

  /// The text in the brackets.
  final Widget label;

  /// Whether it can be pressed.
  final bool enabled;

  /// How far a press has come, 0 to 1.
  final double press;

  /// How far the keyboard's focus has come, 0 to 1.
  final double focus;

  /// Whether it is filled in the accent.
  final bool filled;

  /// The cells between a bracket and the text.
  final int padCols;

  /// Whether it destroys something: the danger colour, `✗` before the text.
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
        Color.lerp(foreground ?? base, theme.background, press)!,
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

/// The same as [TermBracketLabel].
@Deprecated('Use TermBracketLabel. This was deprecated in terminal_ui 4.1.0.')
class TermBracketFace extends TermBracketLabel {
  /// The same as [TermBracketLabel.new].
  const TermBracketFace({
    super.key,
    required super.label,
    required super.enabled,
    required super.press,
    required super.focus,
    super.filled = false,
    super.padCols = 2,
    super.danger = false,
    super.fill,
    super.foreground,
    super.edge,
    super.textStyle,
    super.style,
  });
}
