import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

final MacOs9Picture _line = MacOs9Picture(const [
  '......I......',
  '......I......',
  '.....I.I.....',
  '.....I.I.....',
  'IIIIII.IIIIII',
  '.I.........I.',
  '..I.......I..',
  '...I.....I...',
  '...I.....I...',
  '..I...I...I..',
  '..I.II.II.I..',
  '.III.....III.',
]);
final List<MacOs9Picture> _fill = _halves(const [
  '.............',
  '.............',
  '......I......',
  '......I......',
  '......I......',
  '..IIIIIIIII..',
  '...IIIIIII...',
  '....IIIII....',
  '....IIIII....',
  '...III.III...',
  '...I.....I...',
  '.............',
]);

final MacOs9Picture _largeLine = MacOs9Picture(const [
  '...........I...........',
  '...........I...........',
  '..........I.I..........',
  '..........I.I..........',
  '.........I...I.........',
  '.........I...I.........',
  '........I.....I........',
  '.IIIIIII.......IIIIIII.',
  '..I.................I..',
  '...I...............I...',
  '....I.............I....',
  '.....I...........I.....',
  '......I.........I......',
  '......I.........I......',
  '......I.........I......',
  '......I.........I......',
  '.....I....III....I.....',
  '.....I..II...II..I.....',
  '.....III.......III.....',
  '.....I...........I.....',
]);
final List<MacOs9Picture> _largeFill = _halves(const [
  '.......................',
  '.......................',
  '...........I...........',
  '...........I...........',
  '..........III..........',
  '..........III..........',
  '.........IIIII.........',
  '........IIIIIII........',
  '...IIIIIIIIIIIIIIIII...',
  '....IIIIIIIIIIIIIII....',
  '.....IIIIIIIIIIIII.....',
  '......IIIIIIIIIII......',
  '.......IIIIIIIII.......',
  '.......IIIIIIIII.......',
  '.......IIIIIIIII.......',
  '.......IIIIIIIII.......',
  '......IIII...IIII......',
  '......II.......II......',
  '.......................',
  '.......................',
]);

// The first half of a drawing and the whole.
List<MacOs9Picture> _halves(List<String> rows) => [
  MacOs9Picture([
    for (final row in rows)
      row.substring(0, row.length ~/ 2).padRight(row.length, '.'),
  ]),
  MacOs9Picture(rows),
];

/// Stars that show a rating, and let the user give one.
///
/// ```dart
/// MacOs9Rating(
///   semanticLabel: 'Rate the guide',
///   value: score,
///   onChanged: (next) => setState(() => score = next),
/// )
/// ```
///
/// {@category Choices}
class MacOs9Rating extends StatelessWidget {
  /// Shows [value] of [count] stars.
  const MacOs9Rating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// How many stars are given.
  final double value;

  /// Called with the new rating. Null switches the stars off, unless they are
  /// [readOnly].
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int count;

  /// Whether half a star can be given.
  final bool allowHalf;

  /// Whether the stars only show a rating. Then they are small, also with a
  /// finger.
  final bool readOnly;

  /// What is rated, for screen readers.
  final String? semanticLabel;

  /// The focus node of the stars.
  final FocusNode? focusNode;

  /// Whether the stars take the focus when they appear.
  final bool autofocus;

  /// Its style, over [MacOs9ThemeData.ratingStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final layers = [style, theme.ratingStyle];
    final touched = MacOs9Theme.isTouched(context) && !readOnly;
    // The lines of the focus stand round the last star that is given.
    final last = (value - .001).floor().clamp(0, count - 1);
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: count,
      allowHalf: allowHalf,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: macOs9Cursor(layers),
      layoutBuilder: (context, stars) =>
          MacOs9Row(mainAxisSize: MainAxisSize.min, children: stars),
      itemBuilder: (context, star) {
        final c = theme.colors;
        final states = macOs9Shown(context, {
          ...star.states,
          if (onChanged == null && !readOnly) WidgetState.disabled,
        });
        final look = MacOs9StyleOf(layers, states);
        final disabled = states.contains(WidgetState.disabled);
        final line = touched ? _largeLine : _line;
        final fill = touched ? _largeFill : _fill;
        return MacOs9Align(
          child: MacOs9Paint(
            size: touched ? (36, macOs9TouchHeight) : (17, 18),
            painter: (canvas) {
              final x = (canvas.width - line.width) ~/ 2;
              final y = (canvas.height - line.height) ~/ 2;
              if (star.fill > 0) {
                canvas.picture(
                  fill[star.fill < 1 ? 0 : 1],
                  x,
                  y,
                  c,
                  color: disabled
                      ? c.shades[9]
                      : look.foregroundColor ?? c.highlight,
                );
              }
              canvas.picture(
                line,
                x,
                y,
                c,
                color: disabled ? c.shades[8] : macOs9BoxLine(c),
              );
              if (states.contains(WidgetState.focused) && star.index == last) {
                canvas
                  ..outline(0, 0, canvas.width, canvas.height, c.focus)
                  ..outline(1, 1, canvas.width - 2, canvas.height - 2, c.focus);
              }
            },
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'));
  }
}
