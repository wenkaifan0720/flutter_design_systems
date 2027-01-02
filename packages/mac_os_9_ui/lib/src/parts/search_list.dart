import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';
import 'menu_surface.dart';
import 'search_field.dart';

/// A field to search with, and the list of what it finds below it: the inside of a
/// [MacOs9CommandPalette], and the countries of a [MacOs9PhoneField].
class MacOs9SearchList extends StatelessWidget {
  /// Finds one of [commands].
  const MacOs9SearchList({
    super.key,
    required this.commands,
    required this.hintText,
    required this.maxHeight,
    required this.onSelected,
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

  /// How well a text matches what is typed.
  final int? Function(String text, String query) score;

  /// The name of the list for a screen reader.
  final String? semanticLabel;

  /// Whether [RawCommand.shortcut] is no keys, but something to read, which is
  /// there with a finger too.
  final bool hasDetails;

  /// Whether a row has the tick of what is chosen now; null for a list without
  /// ticks.
  final bool Function(RawCommand command)? isChosen;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    return RawCommandPalette(
      commands: commands,
      focusedByKeysOnly: true,
      maxHeight: maxHeight,
      score: score,
      semanticLabel: semanticLabel,
      listPadding: EdgeInsets.all(grid.size(2)),
      onSelected: onSelected,
      fieldBuilder: (context, field) => MacOs9SearchField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: hintText,
        onSubmitted: (_) => field.submit(),
      ),
      layoutBuilder: (context, field, results) => RawScrollingBody(
        minChildHeight: grid.size(
          macOs9LineOf(context, theme.textTheme.list) + 12,
        ),
        childMayScroll: true,
        top: macOs9Padding(
          context,
          field,
          bottom: MacOs9Theme.isTouched(context) ? 12 : 8,
        ),
        child: MacOs9Paint(
          painter: (canvas) => macOs9ListFrame(canvas, c),
          child: results,
        ),
      ),
      groupBuilder: (context, group) => macOs9Padding(
        context,
        macOs9Label(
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
      emptyBuilder: (context) => macOs9Padding(
        context,
        macOs9Label(
          Text(RawWidgetsLocalizations.of(context).noResultsLabel),
          style: theme.textTheme.list,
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        !disabled &&
        (states.contains(WidgetState.pressed) ||
            !touched &&
                (states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.hovered)));
    final text = theme.textTheme.list;
    final times = macOs9TimesOf(context, text);
    final ink = disabled
        ? c.disabledText
        : lit
        ? c.onPressed
        : c.text;
    final icon = command.leading;
    final row = MacOs9Paint(
      minSize: (0, macOs9RowHeight(context, 18 * times)),
      painter: (canvas) {
        if (lit) canvas.rect(0, 0, canvas.width, canvas.height, c.highlight);
      },
      child: macOs9Padding(
        context,
        MacOs9Row(
          children: [
            if (isChosen case final isChosen?)
              macOs9Padding(
                context,
                MacOs9Paint(
                  size: (macOs9Tick.width * times, macOs9Tick.height * times),
                  painter: (canvas) {
                    if (!isChosen(command)) return;
                    canvas.picture(
                      macOs9Tick,
                      0,
                      0,
                      c,
                      times: times,
                      color: ink,
                    );
                  },
                ),
                end: 6,
              ),
            if (icon != null)
              macOs9Padding(
                context,
                DefaultTextStyle.merge(
                  style: TextStyle(color: ink),
                  child: macOs9Icon(
                    context,
                    icon,
                    times: times,
                    disabled: disabled,
                  ),
                ),
                end: 6,
              ),
            Expanded(
              child: macOs9Label(Text(command.label), style: text, color: ink),
            ),
            if (command.shortcut case final keys?
                when hasDetails || !touched) ...[
              SizedBox(width: grid.size(12)),
              macOs9Label(
                Text(
                  keys,
                  // A number such as +44 reads the same way in every language.
                  textDirection: hasDetails ? TextDirection.ltr : null,
                ),
                style: text,
                color: lit ? ink : c.secondaryText,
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
