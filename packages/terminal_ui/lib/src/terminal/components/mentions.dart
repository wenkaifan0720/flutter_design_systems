/// Mentions and commands in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../primitives/control.dart';
import '../primitives/menu.dart';
import '../primitives/reveal.dart';
import '../primitives/searching.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'pane.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// A list that opens while typing in the field in [child], such as people after
/// "@" or commands after "/".
///
/// Give the field a [RawMentionsController]: its `mentions` are the chosen ones
/// with their places in the text.
///
/// ```dart
/// TermMentions(
///   triggers: [RawMentionTrigger('@', label: 'people', options: people)],
///   child: TermTextField(labelText: 'comment', lines: 3, controller: comment),
/// )
/// ```
class TermMentions extends StatelessWidget {
  /// Mentions for [child].
  const TermMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention in the text; null takes the accent colour.
  final Color Function(RawMention mention)? colorOf;

  /// What holds the text field.
  final Widget child;

  /// Its style, over [TermComponentThemes.mentions]. It is that of the list.
  ///
  /// Doesn't use `mouseCursor`. Also uses `shadows`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    Color ink(RawMention mention) => colorOf?.call(mention) ?? theme.accent;
    // Inside the field's frame, and at most the window.
    int cols(BuildContext overlay) {
      final field = context.findRenderObject();
      final room = field is RenderBox && field.hasSize
          ? field.size.width - grid.cols(2)
          : MediaQuery.sizeOf(overlay).width;
      return math.min(_cols, math.max(_least, grid.colsIn(room) - 2));
    }

    return RawMentions(
      triggers: triggers,
      // One current row, as in a combobox: it takes the accent, and the cursor
      // once a key has moved it.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: 0,
      maxHeight: grid.lines(10),
      // The letters alone: a cell more would push the words apart.
      piecePadding: EdgeInsets.zero,
      pieceStyle: (mention) =>
          TextStyle(color: ink(mention), fontWeight: FontWeight.w700),
      pieceDecoration: (mention) =>
          BoxDecoration(color: termTagGround(ink(mention), theme.background)),
      motion: RawMotion.spring(
        dampingRatio: theme.motion.reveal.dampingRatio,
        stiffness: theme.motion.reveal.stiffness,
      ),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        return TermReveal(
          presence: place.animation,
          above: place.side == RawPopoverSide.above,
          child: SizedBox(
            width: grid.cols(cols(context)),
            child: TermPane(
              raised: true,
              focused: true,
              padding: grid.cells(1),
              style: (style ?? const TermStyle()).merge(
                theme.components.mentions,
              ),
              child: list,
            ),
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: grid.cells(1),
        child: Text(label, style: theme.dimStyle),
      ),
      loadingBuilder: (context) =>
          TermSearching(text: TermLocalizations.of(context).searchingLabel),
      errorBuilder: (context, error) => TermSearchFailed(
        error: error,
        text: TermLocalizations.of(context).searchFailedLabel,
        retryText: TermLocalizations.of(context).retryLabel,
      ),
      optionBuilder: (context, option, states) => _Line(option, states),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(ObjectFlagProperty.has('colorOf', colorOf))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// The list's cells across, its frame's with them, and the fewest beside a very
// narrow field.
const int _cols = 48, _least = 20;

// A line of the list: what leads it, its name and, at the line's end or under
// the name where they don't both fit, what is said about it. A chevron where it
// opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states);

  final RawMentionOption option;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final pressed = states.contains(WidgetState.pressed);
    final quiet = pressed
        ? theme.background
        : termCursorTextColor(
            theme,
            theme.dim,
            states.contains(WidgetState.focused) ? 1 : 0,
          );
    final leading = option.leading;
    final subtitle = option.subtitle;
    return LayoutBuilder(
      builder: (context, box) {
        final before = leading == null
            ? 0.0
            : grid.widthOf(termTextOf(leading) ?? '   ') + grid.cellWidth;
        final room = box.maxWidth - grid.cols(option.isList ? 5 : 2) - before;
        final name = grid.widthOf(option.title);
        final beside =
            subtitle == null ||
            name + grid.cols(2) + grid.widthOf(subtitle) <= room + 0.5;
        Text said(String text, {bool quietly = false}) => Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: quietly ? TextStyle(color: quiet) : null,
        );
        return TermMenuRow(
          states: states,
          lines: beside && !touch ? 1 : 2,
          trailing: !option.isList
              ? null
              : Directionality.of(context) == TextDirection.rtl
              ? theme.glyphs.chevronStart
              : theme.glyphs.chevronEnd,
          label: Row(
            children: [
              if (leading != null) ...[
                leading,
                SizedBox(width: grid.cellWidth),
              ],
              Expanded(
                child: beside
                    ? Row(
                        children: [
                          Expanded(child: said(option.title)),
                          if (subtitle != null) said(subtitle, quietly: true),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          said(option.title),
                          said(subtitle, quietly: true),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
