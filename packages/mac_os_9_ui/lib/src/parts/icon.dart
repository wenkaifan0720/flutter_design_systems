import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';

/// A small drawing of one colour in the middle of 16 by 16 pixels.
///
/// ```dart
/// const MacOs9Icon(MacOs9Icons.add)
/// ```
///
/// {@category Icons}
class MacOs9Icon extends StatelessWidget {
  /// Shows [icon].
  const MacOs9Icon(this.icon, {super.key, this.color});

  /// The drawing, one of [MacOs9Icons] or your own.
  final MacOs9IconData icon;

  /// Its colour; that of the text around it when null.
  final Color? color;

  @override
  Widget build(BuildContext context) => MacOs9Paint(
    size: (16, 16),
    painter: (canvas) {
      final drawing = icon.picture, c = MacOs9Theme.of(context).colors;
      canvas.picture(
        drawing,
        (canvas.width - drawing.width) ~/ 2,
        (canvas.height - drawing.height) ~/ 2,
        c,
        color: color ?? DefaultTextStyle.of(context).style.color ?? c.text,
        directional: icon.matchTextDirection,
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<MacOs9IconData>('icon', icon))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The drawing of a [MacOs9Icon].
///
/// {@category Icons}
@immutable
class MacOs9IconData {
  /// The drawing [rows], with a `#` for each pixel, at most 16 by 16.
  const MacOs9IconData(this.rows, {this.matchTextDirection = false});

  /// The rows, from top to bottom, all of the same length.
  final List<String> rows;

  /// Whether it is the other way round where the text runs from right to left, as
  /// an arrow is.
  final bool matchTextDirection;

  static final Expando<MacOs9Picture> _drawings = Expando();

  /// The drawing.
  MacOs9Picture get picture => _drawings[this] ??= MacOs9Picture([
    for (final row in rows) row.replaceAll('#', 'I'),
  ]);
}

/// The icons: the signs that the controls and most apps need. Draw the
/// others as a [MacOs9IconData], or show an `Icon` of any typeface of icons in
/// their place.
///
/// {@category Icons}
abstract final class MacOs9Icons {
  /// A plus, to make something new.
  static const MacOs9IconData add = MacOs9IconData([
    '......##......',
    '......##......',
    '......##......',
    '......##......',
    '......##......',
    '##############',
    '##############',
    '......##......',
    '......##......',
    '......##......',
    '......##......',
    '......##......',
  ]);

  /// A minus, to take something away or make it smaller.
  static const MacOs9IconData remove = MacOs9IconData([
    '##############',
    '##############',
  ]);

  /// An arrow to the start, to go back.
  static const MacOs9IconData back = MacOs9IconData([
    '.....##.',
    '....##..',
    '...##...',
    '..##....',
    '.##.....',
    '##......',
    '.##.....',
    '..##....',
    '...##...',
    '....##..',
    '.....##.',
  ], matchTextDirection: true);

  /// A cross.
  static const MacOs9IconData close = MacOs9IconData([
    '##......##',
    '.##....##.',
    '..##..##..',
    '...####...',
    '....##....',
    '...####...',
    '..##..##..',
    '.##....##.',
    '##......##',
  ]);

  /// A tick.
  static const MacOs9IconData check = MacOs9IconData([
    '.........#',
    '........##',
    '.......##.',
    '#.....##..',
    '##...##...',
    '.##.##....',
    '..###.....',
    '...#......',
  ]);

  /// Three dots, for more commands.
  static const MacOs9IconData more = MacOs9IconData([
    '##..##..##',
    '##..##..##',
  ]);

  /// A triangle to the start, for the one before.
  static const MacOs9IconData previous = MacOs9IconData([
    '....#',
    '...##',
    '..###',
    '.####',
    '#####',
    '.####',
    '..###',
    '...##',
    '....#',
  ], matchTextDirection: true);

  /// A triangle to the end, for the next one.
  static const MacOs9IconData next = MacOs9IconData([
    '#....',
    '##...',
    '###..',
    '####.',
    '#####',
    '####.',
    '###..',
    '##...',
    '#....',
  ], matchTextDirection: true);

  /// A house, for the first page.
  static const MacOs9IconData home = MacOs9IconData([
    '.......##.......',
    '......####......',
    '.....##..##.....',
    '....##....##....',
    '...##......##...',
    '..##........##..',
    '.##..........##.',
    '################',
    '..#..........#..',
    '..#...####...#..',
    '..#...#..#...#..',
    '..#...#..#...#..',
    '..#...#..#...#..',
    '..############..',
  ]);

  /// A magnifying glass, to look for something.
  static const MacOs9IconData search = MacOs9IconData([
    '...#####......',
    '..#.....#.....',
    '.#.......#....',
    '#.........#...',
    '#.........#...',
    '#.........#...',
    '#.........#...',
    '.#.......#....',
    '..#.....##....',
    '...#####.##...',
    '..........##..',
    '...........##.',
    '............##',
    '.............#',
  ]);

  /// A folder.
  static const MacOs9IconData folder = MacOs9IconData([
    '.####.........',
    '#....#........',
    '#.....#######.',
    '#............#',
    '##############',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '.############.',
  ]);

  /// A sheet with its corner folded, for a document.
  static const MacOs9IconData file = MacOs9IconData([
    '#######...',
    '#.....##..',
    '#.....#.#.',
    '#.....####',
    '#........#',
    '#.######.#',
    '#........#',
    '#.######.#',
    '#........#',
    '#.####...#',
    '#........#',
    '#........#',
    '##########',
  ]);

  /// A tray, for what has come in.
  static const MacOs9IconData inbox = MacOs9IconData([
    '..##########..',
    '..#........#..',
    '.#..........#.',
    '.#..........#.',
    '#............#',
    '#####....#####',
    '#...#....#...#',
    '#...######...#',
    '#............#',
    '#............#',
    '##############',
  ]);

  /// An envelope.
  static const MacOs9IconData mail = MacOs9IconData([
    '##############',
    '##..........##',
    '#.#........#.#',
    '#..#......#..#',
    '#...#....#...#',
    '#....####....#',
    '#...#....#...#',
    '#..#......#..#',
    '#.#........#.#',
    '##############',
  ]);

  /// A sheet of a calendar.
  static const MacOs9IconData calendar = MacOs9IconData([
    '..#.......#..',
    '..#.......#..',
    '#############',
    '#############',
    '#...........#',
    '#.##.##.##..#',
    '#...........#',
    '#.##.##.##..#',
    '#...........#',
    '#.##.##.....#',
    '#...........#',
    '#############',
  ]);

  /// A head and shoulders, for a person.
  static const MacOs9IconData person = MacOs9IconData([
    '....####....',
    '...#....#...',
    '...#....#...',
    '...#....#...',
    '...#....#...',
    '....#..#....',
    '....####....',
    '..##....##..',
    '.#........#.',
    '#..........#',
    '#..........#',
    '############',
  ]);

  /// A pencil, to change something.
  static const MacOs9IconData edit = MacOs9IconData([
    '..........##..',
    '.........#..#.',
    '........#....#',
    '.......#.#..#.',
    '......#...##..',
    '.....#...#....',
    '....#...#.....',
    '...#...#......',
    '..#...#.......',
    '.#.#.#........',
    '.#..#.........',
    '####..........',
    '##............',
  ]);

  /// A bin, to throw something away.
  static const MacOs9IconData trash = MacOs9IconData([
    '....####....',
    '.##########.',
    '............',
    '.##########.',
    '.#........#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#........#.',
    '..########..',
  ]);

  /// A triangle, to play a sound or a film.
  static const MacOs9IconData play = MacOs9IconData([
    '##........',
    '####......',
    '######....',
    '########..',
    '##########',
    '##########',
    '########..',
    '######....',
    '####......',
    '##........',
  ]);

  /// Two bars, to pause it.
  static const MacOs9IconData pause = MacOs9IconData([
    '###..###',
    '###..###',
    '###..###',
    '###..###',
    '###..###',
    '###..###',
    '###..###',
    '###..###',
    '###..###',
    '###..###',
  ]);
}
