import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';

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
  Widget build(BuildContext context) => Win95Paint(
    size: (16, 16),
    painter: (canvas) {
      final drawing = icon.bitmap;
      canvas.bitmap(
        drawing,
        (canvas.width - drawing.width) ~/ 2,
        (canvas.height - drawing.height) ~/ 2,
        color ?? Win95Theme.of(context).colors.text,
        directional: icon.matchTextDirection,
      );
    },
  );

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

/// This package's icons.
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
}
