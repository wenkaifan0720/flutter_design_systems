/// Small marks on a line: a tag naming what something is, a chip that
/// filters, and a badge that counts.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/pointer.dart';
import '../primitives/words.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'feedback.dart';

/// A tag: [label] on a background tinted by [tone], a cell either side, as a
/// terminal prints a label in colour: ` prod `. A toned tag writes its
/// tone's glyph before the text, ` ! prod `, so it reads without colour; a
/// neutral one, the text alone. With [onDeleted] a `×` after the text
/// takes it away.
///
/// ```dart
/// TermTag(label: Text('production'), tone: TermTone.warning)
/// ```
class TermTag extends StatelessWidget {
  /// A tag saying [label].
  const TermTag({
    super.key,
    required this.label,
    this.tone = TermTone.neutral,
    this.onDeleted,
    this.focused = false,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.tag]: `fill` (the
  /// background) and `foreground` (the text).
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  /// Its text.
  final Widget label;

  /// Its tint, and its glyph before the text: neutral is the rule's, with
  /// no glyph.
  final TermTone tone;

  /// Takes it away; null for a tag that stays.
  final VoidCallback? onDeleted;

  /// Whether the keyboard is on it (in a tag input): drawn in inverse
  /// accent.
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final own = RawStyleOf(
      [style, theme.components.tag],
      {if (focused) WidgetState.focused},
    );
    final ink =
        own.foregroundColor ??
        (tone == TermTone.neutral ? theme.foreground : tone.colorIn(theme));
    final ground = focused
        ? theme.accent
        : own.backgroundColor ??
              (tone == TermTone.neutral
                  ? termNeutralTagGround(theme.rule, theme.background)
                  : termTagGround(ink, theme.background));
    final words = focused ? theme.onAccent : ink;
    final padding = own.padding(Directionality.of(context));
    final sized = termSizes(own);
    Widget body = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (padding == null) SizedBox(width: cw),
        if (tone != TermTone.neutral) ...[
          ExcludeSemantics(
            child: Text(
              tone.glyphOf(context.termGlyphs),
              style: theme.boldStyle
                  .merge(own.textStyle)
                  .copyWith(color: words),
            ),
          ),
          SizedBox(width: cw),
        ],
        Flexible(
          child: termLabel(
            context,
            label,
            style: theme.textStyle.merge(own.textStyle).copyWith(color: words),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            iconSize: own.iconSize,
          ),
        ),
        if (onDeleted == null && padding == null) SizedBox(width: cw),
      ],
    );
    if (padding != null) body = Padding(padding: padding, child: body);
    final tag = termBackground(
      own,
      ground,
      sized
          ? termSized(own, body)
          : SizedBox(height: grid.lineHeight, child: body),
    );
    if (onDeleted == null) {
      final name = termTextOf(label);
      return Semantics(
        container: true,
        label: name,
        // The name in place of the words drawn, not beside them.
        excludeSemantics: name != null,
        child: tag,
      );
    }
    // The × is the tag's last two cells; what a tap reaches is the floor
    // (a pointer's line, a finger's two), grown past the tag's end and above
    // and below it, the tag itself one line in the middle.
    final remove = TermTapTarget(
      alignment: AlignmentDirectional.centerStart,
      size: own.tapTargetSize,
      child: RawButton(
        onPressed: onDeleted,
        semanticLabel: TermLocalizations.of(context)
            .removeLabel(termTextOf(label) ?? ''),
        mouseCursor: termMouseCursor([
          style,
          TermTheme.of(context).components.tag,
        ]),
        builder: (context, states, _) => TermStateSprings(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          builder: (context, press, focus) {
            // A press: the two cells in inverse video of the words' ink.
            // The keyboard's focus: the cursor, the accent over them.
            final pressed = press > 0.5;
            final cursor = pressed ? 0.0 : focus;
            return ColoredBox(
              color: pressed
                  ? words
                  : Color.lerp(ground, theme.accent, cursor)!,
              child: SizedBox(
                width: grid.cols(2),
                height: grid.lineHeight,
                child: Center(
                  child: Text(
                    context.termGlyphs.close,
                    style: theme.textStyle.copyWith(
                      // Under the pointer the × takes the accent.
                      color: pressed
                          ? ground
                          : termCursorTextColor(
                              theme,
                              termHoverTextColor(theme, words, states),
                              cursor,
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return Semantics(
      container: true,
      label: termTextOf(label),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: tag),
          remove,
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        EnumProperty<TermTone>('tone', tone, defaultValue: TermTone.neutral),
      )
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'));
  }
}

/// A chip that filters: [label] in round brackets, `(  failed  )`, chosen in
/// inverse video with a `✓`, `( ✓ failed )`: the mark a cell in from the
/// fill's start as the text ends a cell short of its end. It is as wide
/// chosen as not, so choosing moves nothing around it. The keyboard's focus is the cursor over it, its brackets cut
/// out (on a chosen chip, hollow); under the pointer the brackets take the
/// accent.
///
/// ```dart
/// TermChip(
///   label: Text('failed'),
///   selected: onlyFailed,
///   onSelected: (v) => setState(() => onlyFailed = v),
/// )
/// ```
class TermChip extends StatelessWidget {
  /// A filter chip saying [label].
  const TermChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.chip]: `fill` (the
  /// chosen inverse), `foreground` (the text) and `edge` (the round
  /// brackets).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  /// Its text.
  final Widget label;

  /// Whether it is chosen.
  final bool selected;

  /// Called with the new choice; null disables it.
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final enabled = onSelected != null;
    return TermTapTarget(
      size: RawStyleOf([style, theme.components.chip], const {}).tapTargetSize,
      child: RawButton(
        onPressed: enabled ? () => onSelected!(!selected) : null,
        selected: selected,
        // One of many: a toggle button, selected or not, as
        // RawSegmentedButton's many and FilterChip read.
        semanticSelected: selected,
        semanticLabel: termTextOf(label),
        excludeSemantics: termTextOf(label) != null,
        mouseCursor: termMouseCursor([
          style,
          TermTheme.of(context).components.chip,
        ], enabled: enabled),
        builder: (context, states, _) => TermStateSprings(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          builder: (context, press, focus) {
            final own = RawStyleOf([style, theme.components.chip], states);
            final rest = own.foregroundColor ?? theme.foreground;
            final words = !enabled
                ? theme.rule
                : termCursorTextColor(
                    theme,
                    selected
                        ? theme.background
                        : Color.lerp(rest, theme.background, press)!,
                    focus,
                    hollow: selected,
                  );
            final sized = termSizes(own);
            final line = termSideOf(
              own,
              !enabled
                  ? theme.rule.withValues(alpha: 0.6)
                  : termEdgeOf(own) ??
                        termHoverTextColor(theme, theme.rule, states),
              termStrokeWidth(theme, grid),
            );
            final wordStyle = theme.textStyle
                .merge(own.textStyle)
                .copyWith(color: words);
            // Words in a box the app made taller: in the middle of it.
            Widget middle(Widget words) => sized
                ? Align(
                    alignment: own.alignment ?? Alignment.center,
                    widthFactor: 1,
                    child: words,
                  )
                : words;
            final face = CustomPaint(
              painter: TermBracketPainter(
                brackets: theme.brackets.chip,
                glyphStyle: theme.textStyle,
                cursorShape: theme.cursor.shape,
                grid: grid,
                color: line.color,
                stroke: line.width,
                fill: enabled ? own.backgroundColor ?? rest : theme.rule,
                fillAmount: selected ? 1 : press,
                cursor: enabled ? focus : 0,
                cursorColor: theme.cursorColor,
                knockout: theme.onAccent,
                hollow: selected,
                spansHeight: sized,
                outline: termOutlineOf(own),
                textDirection: Directionality.of(context),
              ),
              child: SizedBox(
                height: sized ? null : grid.lineHeight,
                child: middle(
                  Padding(
                    padding:
                        own.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.symmetric(
                          horizontal: grid.cellWidth,
                        ),
                    child: switch (termTextOf(label)) {
                      // Words, as one run of cells: chosen, a space, the
                      // mark, a space, the words and a space; not, the words
                      // between two spaces either side.
                      final said? => Text(
                        selected
                            ? ' ${context.termGlyphs.check} $said '
                            : '  $said  ',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: wordStyle,
                      ),
                      // A widget: the same cells around it.
                      _ => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            selected ? ' ${context.termGlyphs.check} ' : '  ',
                            style: wordStyle,
                          ),
                          Flexible(
                            child: termLabel(
                              context,
                              label,
                              style: wordStyle,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              iconSize: own.iconSize,
                            ),
                          ),
                          SizedBox(width: grid.cols(selected ? 1 : 2)),
                        ],
                      ),
                    },
                  ),
                ),
              ),
            );
            return sized ? termConstrained(own, face) : face;
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

/// A badge that counts: the number in bold on a block of [tone]'s colour, a
/// cell either side, ` 3 `; past [max] it says `99+`. A success, warning or
/// error badge writes its tone's glyph before the number, ` ✗ 3 `, so it
/// reads without colour. A screen reader hears the count and
/// [semanticLabel].
///
/// ```dart
/// Row(children: [Text('failed'), TermBadge(count: 3, semanticLabel: 'failed runs')])
/// ```
class TermBadge extends StatelessWidget {
  /// A badge showing [count].
  const TermBadge({
    super.key,
    required this.count,
    this.tone = TermTone.info,
    this.max = 99,
    this.semanticLabel,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.badge]: `fill` (the
  /// block) and `foreground` (the number).
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment` and `textStyle`.
  final TermStyle? style;

  /// The number.
  final int count;

  /// Its text colour, and for a success, warning or error its glyph before the
  /// number.
  final TermTone tone;

  /// The most it writes out.
  final int max;

  /// What it counts.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.badge], const {});
    final ink =
        own.backgroundColor ??
        (tone == TermTone.neutral ? theme.dim : tone.colorIn(theme));
    final digits = RawWidgetsLocalizations.of(context);
    final counted = digits.formatDecimal(count);
    final number = count > max ? '${digits.formatDecimal(max)}+' : counted;
    final marked = switch (tone) {
      TermTone.success || TermTone.warning || TermTone.error => true,
      TermTone.neutral || TermTone.info => false,
    };
    final text = marked
        ? '${tone.glyphOf(context.termGlyphs)} $number'
        : number;
    return Semantics(
      label: semanticLabel == null ? counted : '$counted $semanticLabel',
      excludeSemantics: true,
      child: termBackground(
        own,
        ink,
        termSized(
          own,
          alignment: AlignmentDirectional.center,
          SizedBox(
            height: termSizes(own) ? null : grid.lineHeight,
            child: Padding(
              padding:
                  own.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.symmetric(horizontal: grid.cellWidth),
              child: Center(
                widthFactor: 1,
                heightFactor: termSizes(own) ? 1 : null,
                child: Text(
                  text,
                  style: theme.boldStyle
                      .merge(own.textStyle)
                      .copyWith(color: own.foregroundColor ?? theme.background),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(EnumProperty<TermTone>('tone', tone, defaultValue: TermTone.info));
  }
}
