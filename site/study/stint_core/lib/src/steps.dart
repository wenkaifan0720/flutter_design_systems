import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'fit.dart';

/// A look's progress through named steps, its names never broken inside a
/// word: where a step's column is too narrow for a word ('Planificación', or
/// any name in larger text), the names are set under the steps on one line
/// each, wider than their columns, or, where they would run into each other,
/// the current step's name alone.
class StintSteps extends StatelessWidget {
  /// Creates a [StintSteps].
  const StintSteps({
    super.key,
    required this.names,
    required this.current,
    required this.heard,
    required this.styleOf,
    required this.builder,
    this.column,
    this.inset = 0,
  });

  /// The steps' names.
  final List<String> names;

  /// The step under way, from 0.
  final int current;

  /// The steps as a screen reader hears them where the names are set here:
  /// "Stage 2 of 4, Fieldwork".
  final String heard;

  /// A step's name as the look sets it.
  final TextStyle Function(int step) styleOf;

  /// The look's part, with [names] or, where they are set here, as many empty
  /// ones: their line, the part's last, is where these stand.
  final Widget Function(List<String> names) builder;

  /// How wide each step's column is, the first at the part's start and the
  /// last at its end; null: the steps share the width.
  final double? column;

  /// The room a column keeps at each side of its name.
  final double inset;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final column = this.column ?? box.maxWidth / names.length;
      final whole = [
        for (final (i, name) in names.indexed)
          ...name
              .split(' ')
              .map((word) => textWidth(context, word, styleOf(i))),
      ].every((width) => width <= column - 2 * inset);
      if (whole) return builder(names);
      return Semantics(
        container: true,
        label: heard,
        excludeSemantics: true,
        child: Stack(
          children: [
            builder([for (final _ in names) '']),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: Row(children: _line(context, box.maxWidth, column)),
            ),
          ],
        ),
      );
    },
  );

  /// The names on one line, each centred under its step as far as the edges
  /// let it, or only the current one where two would stand less than a
  /// word's space apart.
  List<Widget> _line(BuildContext context, double width, double column) {
    final widths = [
      for (final (i, name) in names.indexed)
        textWidth(context, name, styleOf(i)).ceilToDouble(),
    ];
    double startOf(int i) {
      final centre =
          column / 2 + i * (width - column) / math.max(1, names.length - 1);
      return (centre - widths[i] / 2).clamp(
        0.0,
        math.max(0.0, width - widths[i]),
      );
    }

    final gap = MediaQuery.textScalerOf(context).scale(8);
    final all = [
      for (var i = 1; i < names.length; i++)
        startOf(i) - startOf(i - 1) - widths[i - 1],
    ].every((space) => space >= gap);
    final line = <Widget>[];
    var end = 0.0;
    for (final (i, name) in names.indexed) {
      if (!all && i != current) continue;
      line
        ..add(SizedBox(width: startOf(i) - end))
        ..add(
          SizedBox(
            width: math.min(widths[i], width),
            child: Text(name, style: styleOf(i), maxLines: 1, softWrap: false),
          ),
        );
      end = startOf(i) + widths[i];
    }
    return line;
  }
}
