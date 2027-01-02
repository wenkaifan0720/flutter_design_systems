import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import 'common.dart';

/// A small drawing of one colour in the middle of 16 by 16 pixels.
///
/// ```dart
/// const Win95Icon(Win95Icons.add)
/// ```
///
/// {@category Icons}
class Win95Icon extends StatelessWidget {
  /// Shows [icon].
  const Win95Icon(this.icon, {super.key, this.color});

  /// The drawing, one of [Win95Icons] or your own.
  final Win95IconData icon;

  /// Its colour; that of the text when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? Win95IconColor.of(context);
    return Win95Paint(
      size: (16, 16),
      painter: (canvas) {
        final drawing = icon.bitmap;
        canvas.bitmap(
          drawing,
          (canvas.width - drawing.width) ~/ 2,
          (canvas.height - drawing.height) ~/ 2,
          ink,
          directional: icon.matchTextDirection,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Win95IconData>('icon', icon))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The drawing of a [Win95Icon].
///
/// {@category Icons}
@immutable
class Win95IconData {
  /// The drawing [rows], with a `#` for each pixel, at most 16 by 16.
  const Win95IconData(this.rows, {this.matchTextDirection = false});

  /// The rows, from top to bottom, all of the same length.
  final List<String> rows;

  /// Whether it is the other way round where the text runs from right to left, as
  /// an arrow is.
  final bool matchTextDirection;

  static final Expando<Win95Bitmap> _drawings = Expando();

  /// The drawing.
  Win95Bitmap get bitmap => _drawings[this] ??= Win95Bitmap(rows);
}

/// The signs that the components and most apps need. Draw the others as a
/// [Win95IconData], or show an `Icon` of any typeface of icons in their place.
///
/// {@category Icons}
abstract final class Win95Icons {
  /// A plus, to make something new.
  static const Win95IconData add = Win95IconData([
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

  /// An arrow to the start, to go back.
  static const Win95IconData back = Win95IconData([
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

  /// A minus, to take away or to make smaller.
  static const Win95IconData remove = Win95IconData([
    '##############',
    '##############',
  ]);

  /// A cross.
  static const Win95IconData close = Win95IconData([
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
  static const Win95IconData check = Win95IconData([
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
  static const Win95IconData more = Win95IconData(['##..##..##', '##..##..##']);

  /// A triangle to the start, for the one before.
  static const Win95IconData previous = Win95IconData([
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
  static const Win95IconData next = Win95IconData([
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
  static const Win95IconData home = Win95IconData([
    '......##........',
    '.....#..#.##....',
    '....#....###....',
    '...#......##....',
    '..#........#....',
    '.#..........#...',
    '##############..',
    '..#........#....',
    '..#..####..#....',
    '..#..#..#..#....',
    '..#..#..#..#....',
    '..#..#..#..#....',
    '..##########....',
  ]);

  /// A magnifying glass, to look for something.
  static const Win95IconData search = Win95IconData([
    '...####......',
    '.##....##....',
    '.#......#....',
    '#........#...',
    '#........#...',
    '#........#...',
    '#........#...',
    '.#......#....',
    '.##....###...',
    '...####.###..',
    '.........###.',
    '..........###',
    '...........##',
  ]);

  /// A folder.
  static const Win95IconData folder = Win95IconData([
    '.#####........',
    '#.....#.......',
    '#......######.',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '##############',
  ]);

  /// A sheet with its corner folded, for a document.
  static const Win95IconData file = Win95IconData([
    '#######...',
    '#.....##..',
    '#.....#.#.',
    '#.....####',
    '#........#',
    '#.#####..#',
    '#........#',
    '#.######.#',
    '#........#',
    '#.####...#',
    '#........#',
    '#........#',
    '##########',
  ]);

  /// A tray, for what has come in.
  static const Win95IconData inbox = Win95IconData([
    '......##......',
    '......##......',
    '......##......',
    '...########...',
    '....######....',
    '.....####.....',
    '......##......',
    '..............',
    '####......####',
    '#..#......#..#',
    '#..########..#',
    '#............#',
    '##############',
  ]);

  /// An envelope.
  static const Win95IconData mail = Win95IconData([
    '##############',
    '##..........##',
    '#.##......##.#',
    '#...##..##...#',
    '#.....##.....#',
    '#............#',
    '#............#',
    '#............#',
    '#............#',
    '##############',
  ]);

  /// A sheet of a calendar.
  static const Win95IconData calendar = Win95IconData([
    '#############',
    '#############',
    '#############',
    '#...........#',
    '#.##.##.##..#',
    '#.##.##.##..#',
    '#...........#',
    '#.##.##.##..#',
    '#.##.##.##..#',
    '#...........#',
    '#.##.##.....#',
    '#.##.##.....#',
    '#...........#',
    '#############',
  ]);

  /// A head and shoulders, for a person.
  static const Win95IconData person = Win95IconData([
    '....####....',
    '...#....#...',
    '...#....#...',
    '...#....#...',
    '...#....#...',
    '....####....',
    '............',
    '..########..',
    '.#........#.',
    '#..........#',
    '#..........#',
    '############',
  ]);

  /// A pencil, to change something.
  static const Win95IconData edit = Win95IconData([
    '.........##..',
    '........#.##.',
    '.......#...##',
    '......#...#.#',
    '.....#...#.#.',
    '....#...#.#..',
    '...#...#.#...',
    '..#...#.#....',
    '.#...#.#.....',
    '.##.#.#......',
    '#..###.......',
    '##.#.........',
    '###..........',
  ]);

  /// A bin, to throw something away.
  static const Win95IconData trash = Win95IconData([
    '....####....',
    '############',
    '#..........#',
    '############',
    '.#........#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#........#.',
    '.##########.',
  ]);

  /// A triangle, to play a sound or a film.
  static const Win95IconData play = Win95IconData([
    '##.......',
    '####.....',
    '######...',
    '########.',
    '#########',
    '########.',
    '######...',
    '####.....',
    '##.......',
  ]);

  /// Two bars, to pause it.
  static const Win95IconData pause = Win95IconData([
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
