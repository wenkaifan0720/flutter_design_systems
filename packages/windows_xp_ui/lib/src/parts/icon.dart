import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';

/// A small drawing of one colour in the middle of 16 by 16 pixels.
///
/// ```dart
/// const WinXpIcon(WinXpIcons.add)
/// ```
///
/// {@category Icons}
class WinXpIcon extends StatelessWidget {
  /// Shows [icon].
  const WinXpIcon(this.icon, {super.key, this.color});

  /// The drawing, one of [WinXpIcons] or your own.
  final WinXpIconData icon;

  /// Its colour; null takes the one of the text beside it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink =
        color ??
        context.dependOnInheritedWidgetOfExactType<IconTheme>()?.data.color ??
        WinXpTheme.of(context).colors.text;
    return WinXpPaint(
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
      ..add(DiagnosticsProperty<WinXpIconData>('icon', icon))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The drawing of a [WinXpIcon].
///
/// {@category Icons}
@immutable
class WinXpIconData {
  /// The drawing [rows], with a `#` for each pixel, at most 16 by 16.
  const WinXpIconData(this.rows, {this.matchTextDirection = false});

  /// The rows, from top to bottom, all of the same length.
  final List<String> rows;

  /// Whether it is the other way round where the text runs from right to left, as
  /// an arrow is.
  final bool matchTextDirection;

  static final Expando<WinXpBitmap> _drawings = Expando();

  /// The drawing.
  WinXpBitmap get bitmap => _drawings[this] ??= WinXpBitmap(rows);
}

/// This package's icons.
///
/// {@category Icons}
abstract final class WinXpIcons {
  /// A plus, to make something new.
  static const WinXpIconData add = WinXpIconData([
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
  static const WinXpIconData back = WinXpIconData([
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
  static const WinXpIconData close = WinXpIconData([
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
  static const WinXpIconData check = WinXpIconData([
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
  static const WinXpIconData more = WinXpIconData(['##..##..##', '##..##..##']);

  /// A triangle to the start, for the one before.
  static const WinXpIconData previous = WinXpIconData([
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
  static const WinXpIconData next = WinXpIconData([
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
