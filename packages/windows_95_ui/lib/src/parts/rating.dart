import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

final Win95Bitmap _line = Win95Bitmap(const [
  '......#......',
  '......#......',
  '.....#.#.....',
  '.....#.#.....',
  '######.######',
  '.#.........#.',
  '..#.......#..',
  '...#.....#...',
  '...#.....#...',
  '..#...#...#..',
  '..#.##.##.#..',
  '.###.....###.',
]);
final List<Win95Bitmap> _fill = _halves(const [
  '.............',
  '.............',
  '......#......',
  '......#......',
  '......#......',
  '..#########..',
  '...#######...',
  '....#####....',
  '....#####....',
  '...###.###...',
  '...#.....#...',
  '.............',
]);

final Win95Bitmap _largeLine = Win95Bitmap(const [
  '...........#...........',
  '...........#...........',
  '..........#.#..........',
  '..........#.#..........',
  '.........#...#.........',
  '.........#...#.........',
  '........#.....#........',
  '.#######.......#######.',
  '..#.................#..',
  '...#...............#...',
  '....#.............#....',
  '.....#...........#.....',
  '......#.........#......',
  '......#.........#......',
  '......#.........#......',
  '......#.........#......',
  '.....#....###....#.....',
  '.....#..##...##..#.....',
  '.....###.......###.....',
  '.....#...........#.....',
]);
final List<Win95Bitmap> _largeFill = _halves(const [
  '.......................',
  '.......................',
  '...........#...........',
  '...........#...........',
  '..........###..........',
  '..........###..........',
  '.........#####.........',
  '........#######........',
  '...#################...',
  '....###############....',
  '.....#############.....',
  '......###########......',
  '.......#########.......',
  '.......#########.......',
  '.......#########.......',
  '.......#########.......',
  '......####...####......',
  '......##.......##......',
  '.......................',
  '.......................',
]);

// The first half of a drawing and the whole.
List<Win95Bitmap> _halves(List<String> rows) => [
  Win95Bitmap([
    for (final row in rows)
      row.substring(0, row.length ~/ 2).padRight(row.length, '.'),
  ]),
  Win95Bitmap(rows),
];

/// Stars that show a rating, and let the user give one.
///
/// ```dart
/// Win95Rating(
///   semanticLabel: 'Rate the guide',
///   value: score,
///   onChanged: (next) => setState(() => score = next),
/// )
/// ```
///
/// {@category Choices}
class Win95Rating extends StatelessWidget {
  /// Shows [value] of [count] stars.
  const Win95Rating({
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

  /// Its style, over [Win95ThemeData.ratingStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final layers = [style, theme.ratingStyle];
    final touched = Win95Theme.isTouched(context) && !readOnly;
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
      mouseCursor: win95Cursor(layers),
      layoutBuilder: (context, stars) =>
          Row(mainAxisSize: MainAxisSize.min, children: stars),
      itemBuilder: (context, star) {
        final c = theme.colors;
        final states = {
          ...star.states,
          if (onChanged == null && !readOnly) WidgetState.disabled,
        };
        final look = Win95StyleOf(layers, states);
        final disabled = states.contains(WidgetState.disabled);
        final line = touched ? _largeLine : _line;
        final fill = touched ? _largeFill : _fill;
        return Win95Align(
          child: Win95Paint(
            size: touched ? (36, 40) : (17, 18),
            painter: (canvas) {
              final x = (canvas.width - line.width) ~/ 2;
              final y = (canvas.height - line.height) ~/ 2;
              if (star.fill > 0) {
                canvas.bitmap(
                  fill[star.fill < 1 ? 0 : 1],
                  x,
                  y,
                  disabled
                      ? c.disabledText
                      : look.foregroundColor ?? const Color(0xFFFFCC00),
                );
              }
              canvas.bitmap(line, x, y, disabled ? c.disabledText : c.text);
              if (states.contains(WidgetState.focused) && star.index == last) {
                canvas.dots(0, 0, canvas.width, canvas.height, c.text);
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
