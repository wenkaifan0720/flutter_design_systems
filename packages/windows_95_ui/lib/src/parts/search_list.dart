import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'search_field.dart';

/// A field to search with, and the list of what it finds below it: the inside of a
/// [Win95CommandPalette], and the countries of a [Win95PhoneField].
class Win95SearchList extends StatelessWidget {
  /// Finds one of [commands].
  const Win95SearchList({
    super.key,
    required this.commands,
    required this.hintText,
    required this.maxHeight,
    required this.onSelected,
    this.layers = const [],
    this.score = rawMatchScore,
    this.semanticLabel,
    this.hasDetails = false,
    this.isChosen,
  });

  /// What can be found.
  final List<RawCommand> commands;

  /// The pale words in the empty field.
  final String hintText;

  /// The tallest that the list gets, in logical pixels.
  final double maxHeight;

  /// Called with what is chosen; null calls its own [RawCommand.onPressed].
  final ValueChanged<RawCommand>? onSelected;

  /// The styles of the rows.
  final List<Win95Style?> layers;

  /// How well a text matches what is typed.
  final int? Function(String text, String query) score;

  /// The name of the list for a screen reader.
  final String? semanticLabel;

  /// Whether [RawCommand.shortcut] is no keys, but something to read, which is there
  /// with a finger too.
  final bool hasDetails;

  /// Whether a row has the tick of what is chosen now; null for a list without
  /// ticks.
  final bool Function(RawCommand command)? isChosen;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return RawCommandPalette(
      commands: commands,
      focusedByKeysOnly: true,
      maxHeight: maxHeight,
      score: score,
      semanticLabel: semanticLabel,
      listPadding: EdgeInsets.all(grid.size(2)),
      onSelected: onSelected,
      fieldBuilder: (context, field) => Win95SearchField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: hintText,
        onSubmitted: (_) => field.submit(),
      ),
      layoutBuilder: (context, field, results) => RawScrollingBody(
        minChildHeight: grid.size(
          win95LineOf(context, theme.textTheme.body) + 12,
        ),
        childMayScroll: true,
        top: win95Padding(
          context,
          field,
          bottom: Win95Theme.isTouched(context) ? 12 : 8,
        ),
        child: Win95Paint(
          painter: (canvas) => win95ListFrame(canvas, c),
          child: results,
        ),
      ),
      groupBuilder: (context, group) => win95Padding(
        context,
        win95Label(
          context,
          Text(group),
          style: theme.textTheme.caption.copyWith(fontWeight: FontWeight.w700),
          color: c.secondaryText,
        ),
        start: 6,
        top: 6,
        end: 6,
        bottom: 2,
      ),
      itemBuilder: _row,
      emptyBuilder: (context) => win95Padding(
        context,
        win95Label(
          context,
          Text(words.noResultsLabel),
          style: theme.textTheme.body,
          color: c.secondaryText,
        ),
        start: 6,
        top: 6,
        end: 6,
        bottom: 6,
      ),
    );
  }

  Widget _row(
    BuildContext context,
    RawCommand command,
    Set<WidgetState> states,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        !disabled &&
        (states.contains(WidgetState.pressed) ||
            !touched &&
                (states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.hovered)));
    final look = Win95StyleOf(layers, states);
    final text = look.text(theme.textTheme.body);
    final times = win95TimesOf(context, text);
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (lit ? c.onSelection : c.fieldText);
    final icon = command.leading;
    final row = Win95Paint(
      minSize: (0, win95RowHeight(context, 18 * times)),
      painter: (canvas) {
        if (lit) {
          canvas.rect(
            0,
            0,
            canvas.width,
            canvas.height,
            look.backgroundColor ?? c.selection,
          );
        }
      },
      child: win95Padding(
        context,
        Row(
          children: [
            if (isChosen case final isChosen?)
              win95Padding(
                context,
                Win95Paint(
                  size: (win95Tick.width * times, win95Tick.height * times),
                  painter: (canvas) {
                    if (!isChosen(command)) return;
                    canvas.bitmap(win95Tick, 0, 0, ink, times: times);
                  },
                ),
                end: 6,
              ),
            if (icon != null)
              win95Padding(
                context,
                win95Icon(
                  context,
                  icon,
                  times: times,
                  disabled: disabled,
                  color: ink,
                ),
                end: 6,
              ),
            Expanded(
              child: win95Label(
                context,
                Text(command.label),
                style: text,
                color: ink,
              ),
            ),
            if (command.shortcut case final keys?
                when hasDetails || !touched) ...[
              SizedBox(width: grid.size(12)),
              win95Label(
                context,
                Text(
                  keys,
                  // A number such as +44 reads the same way in every language.
                  textDirection: hasDetails ? TextDirection.ltr : null,
                ),
                style: text,
                color: lit || disabled ? ink : c.secondaryText,
              ),
            ],
          ],
        ),
        start: 6,
        end: 6,
      ),
    );
    final chosen = isChosen?.call(command);
    return chosen == null ? row : Semantics(selected: chosen, child: row);
  }
}
