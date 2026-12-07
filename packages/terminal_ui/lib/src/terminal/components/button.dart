/// Buttons: a label in brackets, `[ Deploy ]`, pressed in inverse video and
/// focused under the cursor.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/danger_mark.dart';
import '../primitives/words.dart';
import '../primitives/pointer.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import 'key_hint.dart';

/// A button, as a terminal program draws one: its [label] in brackets,
/// `[ Deploy ]`, one line tall and as many cells wide as the label and its
/// brackets take, with the key that works it written after it.
///
/// A press fills the cells between the brackets in inverse video; the
/// keyboard's focus is the cursor, a block of the accent over every cell
/// with the brackets cut out of it (on a filled button, hollow: the bracket
/// cells in the accent, the fill cleared); under the pointer its brackets
/// take the accent (a filled one's, the text colour), the rest as it was.
/// [onPressed] null disables it.
///
/// [TermButton.filled] is a screen's one primary action, filled in the
/// accent; [isDestructiveAction] draws either in the danger colour, the
/// danger's `✗` before its text: `[ ✗ delete ]`.
///
/// ```dart
/// TermButton(
///   label: Text('Cancel'),
///   shortcut: const SingleActivator(LogicalKeyboardKey.escape),
///   onPressed: () {},
/// )
/// ```
///
/// Reads [TermStyle]'s `fill` (between the brackets), `foreground` (the
/// label), `edge` (the brackets) and `textStyle`.
class TermButton extends StatelessWidget {
  /// A bracketed button.
  const TermButton({
    super.key,
    required this.label,
    this.onPressed,
    this.shortcut,
    this.isDestructiveAction = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : filled = false;

  /// The screen's primary button: the cells between its brackets filled in
  /// the accent (or, destructive, the danger colour).
  const TermButton.filled({
    super.key,
    required this.label,
    this.onPressed,
    this.shortcut,
    this.isDestructiveAction = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : filled = true;

  /// The text in the brackets.
  /// What it says: a [Text] in Terminal's text, or any widget (an icon and
  /// text in a row), snapped to whole cells.
  final Widget label;

  /// Called on a press, Return or Space; null disables the button.
  final VoidCallback? onPressed;

  /// The key that works this action, written after the button. The app
  /// binds it (with `Shortcuts` or `CallbackShortcuts`); the button shows
  /// it.
  final SingleActivator? shortcut;

  /// Whether the action destroys something: drawn in the danger colour, `✗`
  /// before the text (a screen reader hears the text alone).
  final bool isDestructiveAction;

  /// Whether the button is filled (the primary action).
  final bool filled;

  /// {@template term.focusNode}
  /// Its focus; one given is the caller's to dispose, and null makes and
  /// disposes its own.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template term.autofocus}
  /// Whether it takes focus when first shown.
  /// {@endtemplate}
  final bool autofocus;

  /// Overrides for the fill, the label, the brackets and the text's style,
  /// by state.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final stroke = termStrokeWidth(theme, grid);
    final keys = shortcut == null || !termKeysShown(context)
        ? null
        : termKeyLabel(shortcut!);
    final ink = isDestructiveAction ? theme.danger : theme.accent;
    return TermTapTarget(
      size: RawStyleOf([
        style,
        if (isDestructiveAction) theme.components.destructiveButton,
        filled ? theme.components.filledButton : theme.components.button,
      ], const {}).tapTargetSize,
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: termTextOf(label),
        semanticHint: keys,
        excludeSemantics: termTextOf(label) != null,
        mouseCursor: termMouseCursor([
          style,
          if (isDestructiveAction)
            TermTheme.of(context).components.destructiveButton,
          filled
              ? TermTheme.of(context).components.filledButton
              : TermTheme.of(context).components.button,
        ], enabled: onPressed != null),
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final own = RawStyleOf([
            style,
            if (isDestructiveAction) theme.components.destructiveButton,
            filled ? theme.components.filledButton : theme.components.button,
          ], states);
          return TermStateSprings(
            pressed: states.contains(WidgetState.pressed),
            focused: states.contains(WidgetState.focused),
            builder: (context, press, focus) {
              final Color words;
              final Color brackets;
              final Color? fill;
              final double fillAmount;
              if (disabled) {
                fill = filled ? theme.rule.withValues(alpha: 0.35) : null;
                words = filled ? theme.dimOnFill : theme.rule;
                brackets = theme.rule.withValues(alpha: 0.6);
                fillAmount = 1;
              } else if (filled) {
                // The cursor on a filled button hollows it: its bracket
                // cells in the accent, its fill cleared, its words in the
                // accent on the ground.
                final base = ink;
                fill = Color.lerp(base, theme.foreground, press * 0.4);
                fillAmount = 1;
                words = termCursorTextColor(
                  theme,
                  theme.onAccent,
                  focus,
                  hollow: true,
                );
                brackets = termHoverTextColor(
                  theme,
                  base,
                  states,
                  to: theme.foreground,
                );
              } else if (own.backgroundColor case final ground?) {
                // An app's ground under the words at rest, as a style's fill
                // is; a press deepens it.
                fill = Color.lerp(ground, theme.foreground, press * 0.4);
                fillAmount = 1;
                words = termCursorTextColor(
                  theme,
                  isDestructiveAction ? theme.danger : theme.foreground,
                  focus,
                );
                brackets = termHoverTextColor(
                  theme,
                  theme.rule,
                  states,
                  to: isDestructiveAction ? theme.danger : null,
                );
              } else {
                // The cursor over the rest: a block of the accent, the
                // brackets taken in and cut out of it.
                fill = isDestructiveAction ? theme.danger : theme.foreground;
                fillAmount = press;
                words = termCursorTextColor(
                  theme,
                  Color.lerp(
                    isDestructiveAction ? theme.danger : theme.foreground,
                    theme.background,
                    press,
                  )!,
                  focus,
                );
                brackets = termHoverTextColor(
                  theme,
                  theme.rule,
                  states,
                  to: isDestructiveAction ? theme.danger : null,
                );
              }
              final line = termSideOf(own, termEdgeOf(own) ?? brackets, stroke);
              final face = termConstrained(
                own,
                CustomPaint(
                  painter: TermBracketPainter(
                    brackets: theme.brackets.button,
                    glyphStyle: theme.textStyle,
                    cursorShape: theme.cursor.shape,
                    grid: grid,
                    color: line.color,
                    stroke: line.width,
                    fill: !disabled && !filled
                        ? fill
                        : own.backgroundColor ?? fill,
                    fillAmount: fillAmount,
                    cursor: disabled ? 0 : focus,
                    cursorColor: theme.cursorColor,
                    knockout: theme.onAccent,
                    hollow: filled,
                    spansHeight: true,
                    outline: termOutlineIn(
                      context,
                      own,
                      style,
                      states: states,
                      control: true,
                    ),
                    textDirection: Directionality.of(context),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: grid.lineHeight),
                    child: Padding(
                      padding:
                          own.padding(Directionality.of(context)) ??
                          EdgeInsetsDirectional.symmetric(
                            horizontal: grid.cols(2),
                          ),
                      // Given more width than its words (a dialog's stacked
                      // keys, each as wide as the dialog), the words stand in
                      // the middle, between the brackets. Given less, they
                      // wrap onto more lines and the brackets grow with them,
                      // as a Material button's label wraps: an action is never
                      // cut short.
                      // An app's alignment places them in a face it sized.
                      child: Align(
                        alignment: own.alignment ?? Alignment.center,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Builder(
                          builder: (context) {
                            final wordStyle = theme.textStyle
                                .merge(own.textStyle)
                                .copyWith(color: own.foregroundColor ?? words);
                            return TermDangerMarked(
                              marked: isDestructiveAction,
                              style: wordStyle,
                              child: termLabel(
                                context,
                                label,
                                textAlign: TextAlign.center,
                                style: wordStyle,
                                iconSize: own.iconSize,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              );
              if (keys == null) return face;
              // Where the line is short, the label gives way (it wraps)
              // and the key stays.
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: face),
                  SizedBox(width: grid.cellWidth),
                  ExcludeSemantics(child: TermKey(keys)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('filled', value: filled, ifTrue: 'filled'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<SingleActivator>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

/// A one-glyph button: [glyph] in brackets, `[?]`, three cells wide,
/// read to a screen reader as [semanticLabel]. Under the pointer its
/// brackets take the accent.
///
/// ```dart
/// TermIconButton(glyph: Text('?'), semanticLabel: 'Help', onPressed: () {})
/// ```
///
/// Reads [TermStyle]'s `fill`, `foreground`, `edge` and `textStyle`, as
/// [TermButton] does.
class TermIconButton extends StatelessWidget {
  /// A bracketed glyph.
  const TermIconButton({
    super.key,
    required this.glyph,
    required this.semanticLabel,
    this.onPressed,
    this.selected,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The one character in the brackets (`?`, `≡`, `×`, `/`).
  /// The glyph: a [Text] of one character, or any widget (an [Icon] is a
  /// line's size), in the button's colour.
  final Widget glyph;

  /// What a screen reader says it does.
  final String semanticLabel;

  /// Called on a press; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is a toggle that is on (drawn in inverse video); null for an
  /// ordinary button.
  final bool? selected;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides for the fill, the glyph, the brackets and the text's style.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final stroke = termStrokeWidth(theme, grid);
    final on = selected ?? false;
    return TermTapTarget(
      size: RawStyleOf([
        style,
        theme.components.iconButton,
      ], const {}).tapTargetSize,
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        selected: on,
        // A toggle stays a button, read as selected or not, as
        // IconButton(isSelected:) is.
        semanticSelected: selected,
        semanticLabel: semanticLabel,
        mouseCursor: termMouseCursor([
          style,
          TermTheme.of(context).components.iconButton,
        ], enabled: onPressed != null),
        builder: (context, states, _) {
          final disabled = states.contains(WidgetState.disabled);
          final own = RawStyleOf([style, theme.components.iconButton], states);
          return TermStateSprings(
            pressed: states.contains(WidgetState.pressed),
            focused: states.contains(WidgetState.focused),
            builder: (context, press, focus) {
              final amount = on ? 1.0 : press;
              final words = disabled
                  ? theme.rule
                  : termCursorTextColor(
                      theme,
                      Color.lerp(theme.foreground, theme.background, amount)!,
                      focus,
                      hollow: on,
                    );
              final line = termSideOf(
                own,
                termEdgeOf(own) ??
                    (disabled
                        ? theme.rule.withValues(alpha: 0.6)
                        : termHoverTextColor(theme, theme.rule, states)),
                stroke,
              );
              final size = termControlSize(
                own,
                Size(grid.cols(3), grid.lineHeight),
              );
              return CustomPaint(
                painter: TermBracketPainter(
                  brackets: theme.brackets.button,
                  glyphStyle: theme.textStyle,
                  cursorShape: theme.cursor.shape,
                  grid: grid,
                  color: line.color,
                  stroke: line.width,
                  fill:
                      own.backgroundColor ??
                      (disabled ? null : theme.foreground),
                  fillAmount: amount,
                  cursor: disabled ? 0 : focus,
                  cursorColor: theme.cursorColor,
                  knockout: theme.onAccent,
                  hollow: on,
                  spansHeight: termSizes(own),
                  outline: termOutlineIn(
                    context,
                    own,
                    style,
                    states: states,
                    control: true,
                  ),
                  textDirection: Directionality.of(context),
                ),
                child: SizedBox(
                  width: size.width,
                  height: size.height,
                  child: Center(
                    child: ExcludeSemantics(
                      child: termLabel(
                        context,
                        glyph,
                        // As given, never mirrored: a `>` prompt stays `>` in
                        // a right-to-left app; a glyph that points (a back
                        // arrow, a month's ‹ ›) is its caller's to pick.
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        softWrap: false,
                        style: theme.textStyle
                            .merge(own.textStyle)
                            .copyWith(color: own.foregroundColor ?? words),
                        iconSize: own.iconSize,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('glyph', glyph))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: null),
      );
  }
}
