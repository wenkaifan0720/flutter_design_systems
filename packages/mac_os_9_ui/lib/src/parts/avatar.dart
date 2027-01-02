import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The size of the room for [icon] before a text that is [times] as large, in
/// pixels: 16 for each. A person where a finger is used has 28, with any text.
int macOs9IconSizeOf(BuildContext context, Widget? icon, int times) =>
    icon is MacOs9Avatar && MacOs9Theme.isTouched(context) ? 28 : 16 * times;

/// A picture of a person, or the first letters of their name on a colour.
///
/// The same letters always have the same colour. An agent has a small computer
/// with its letter on the screen: [MacOs9Avatar.agent].
///
/// ```dart
/// const MacOs9Avatar(initials: 'MR')
/// ```
///
/// {@category Lists}
class MacOs9Avatar extends StatelessWidget {
  /// A person, with [image] or else with [initials].
  const MacOs9Avatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 32,
    this.semanticLabel,
    this.style,
  }) : _isAgent = false;

  /// An agent, as a small computer with the first of [initials] on its screen.
  const MacOs9Avatar.agent({
    super.key,
    required this.initials,
    this.size = 32,
    this.semanticLabel,
    this.style,
  }) : image = null,
       _isAgent = true;

  final bool _isAgent;

  /// One or two letters.
  final String initials;

  /// The picture. The letters are shown until it has loaded.
  final ImageProvider? image;

  /// Its width and height, with any text size.
  final double size;

  /// The name for a screen reader, if it isn't written beside it.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.avatarStyle].
  ///
  /// Uses only `backgroundColor`, which is the screen of an agent,
  /// `foregroundColor` and `textStyle`.
  final MacOs9Style? style;

  // The ground and the letters.
  static const List<(Color, Color)> _colors = [
    (Color(0xFFFF99CC), Color(0xFF660033)),
    (Color(0xFF99CCFF), Color(0xFF003366)),
    (Color(0xFFFFCC66), Color(0xFF553300)),
    (Color(0xFF99DD99), Color(0xFF004400)),
    (Color(0xFFCC99FF), Color(0xFF330066)),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.avatarStyle], const {});
    final side = math.max(8, grid.round(size));
    final words = look.text(
      macOs9LettersAt(
        context,
        macOs9FontFamily,
        12,
        math.max(1, (side + 4) ~/ 32),
      ),
    );
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: _isAgent
          ? _agent(context, side, words, look)
          : _person(context, side, words, look),
    );
  }

  Widget _person(
    BuildContext context,
    int side,
    TextStyle words,
    MacOs9StyleOf look,
  ) {
    final picture = image;
    final (own, letters) =
        _colors[initials.codeUnits.fold(0, (a, b) => (a * 12 + b) % 58) %
            _colors.length];
    final ground = look.backgroundColor ?? own;
    final ink = look.foregroundColor ?? letters;
    return MacOs9Paint(
      size: (side, side),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(1, 0, w - 2, h, const Color(0xFF000000))
          ..rect(0, 1, w, h - 2, const Color(0xFF000000))
          ..rect(1, 1, w - 2, h - 2, ground);
      },
      foregroundPainter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final shade = ink.withValues(alpha: .53);
        canvas
          ..rect(1, 1, w - 3, 1, const Color(0xFFFFFFFF))
          ..rect(1, 2, 1, h - 4, const Color(0xFFFFFFFF))
          ..rect(2, h - 2, w - 3, 1, shade)
          ..rect(w - 2, 2, 1, h - 4, shade);
      },
      child: macOs9Padding(
        context,
        Stack(
          fit: StackFit.expand,
          children: [
            MacOs9Align(
              child: macOs9Label(
                Text(
                  initials,
                  // A plus stands before its number everywhere.
                  textDirection: initials.startsWith('+')
                      ? TextDirection.ltr
                      : null,
                ),
                style: macOs9Fitting(context, initials, [
                  words,
                  macOs9LettersAt(context, macOs9SmallFontFamily, 10),
                ], side - 4),
                color: ink,
                alignment: Alignment.center,
              ),
            ),
            if (picture != null)
              Image(
                image: picture,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
          ],
        ),
        start: 1,
        top: 1,
        end: 1,
        bottom: 1,
      ),
    );
  }

  Widget _agent(
    BuildContext context,
    int side,
    TextStyle words,
    MacOs9StyleOf look,
  ) {
    final c = MacOs9Theme.of(context).colors;
    final letter = initials.isEmpty ? '' : initials.characters.first;
    final (parts, wide, up) = side >= 28
        ? (_large, 32, 6)
        : side >= 24
        ? (_middle, 24, 3)
        : (_small, 16, 0);
    final times = math.max(1, (side + 4) ~/ wide);
    return MacOs9Paint(
      size: (side, side),
      painter: (canvas) => _drawAgent(
        canvas,
        c,
        parts,
        wide,
        times,
        look.backgroundColor ?? c.accent.deep,
      ),
      child: up == 0
          ? null
          : MacOs9Align(
              child: macOs9Shift(
                context,
                0,
                -up * times,
                macOs9Label(
                  Text(letter),
                  style: up == 6
                      ? words
                      : look.text(
                          macOs9LettersAt(
                            context,
                            macOs9SmallFontFamily,
                            10,
                            1,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                  color: look.foregroundColor ?? const Color(0xFFFFFFFF),
                  alignment: Alignment.center,
                ),
              ),
            ),
    );
  }

  // A little computer, the same in light and in dark mode.
  static void _drawAgent(
    MacOs9Canvas canvas,
    MacOs9Colors c,
    List<(int, int, int, int, int)> parts,
    int wide,
    int times,
    Color screen,
  ) {
    final x = (canvas.width - wide * times) ~/ 2;
    final y = (canvas.height - wide * times) ~/ 2;
    for (final (left, top, w, h, color) in parts) {
      canvas.rect(
        x + left * times,
        y + top * times,
        w * times,
        h * times,
        switch (color) {
          -1 => screen,
          -2 => c.accent.dark,
          -3 => c.accent.base,
          _ => Color(0xFF000000 | color),
        },
      );
    }
  }

  // Areas of one colour: left, top, width, height.
  static const List<(int, int, int, int, int)> _large = [
    (5, 0, 22, 1, 0x000000),
    (4, 1, 24, 27, 0x000000),
    (5, 1, 22, 26, 0xDDDDDD),
    (5, 1, 21, 1, 0xFFFFFF),
    (5, 1, 1, 25, 0xFFFFFF),
    (26, 2, 1, 25, 0x999999),
    (8, 4, 16, 13, 0x000000),
    (9, 5, 14, 11, -1),
    (9, 5, 14, 1, -2),
    (17, 21, 7, 1, 0x000000),
    (17, 22, 7, 1, 0xFFFFFF),
    (8, 21, 3, 2, -3),
    (6, 28, 20, 3, 0x000000),
    (7, 28, 18, 2, 0xBBBBBB),
  ];
  static const List<(int, int, int, int, int)> _middle = [
    (4, 0, 16, 1, 0x000000),
    (3, 1, 18, 20, 0x000000),
    (4, 1, 16, 19, 0xDDDDDD),
    (4, 1, 15, 1, 0xFFFFFF),
    (4, 1, 1, 18, 0xFFFFFF),
    (19, 2, 1, 18, 0x999999),
    (6, 3, 12, 11, 0x000000),
    (7, 4, 10, 9, -1),
    (7, 4, 10, 1, -2),
    (12, 16, 6, 1, 0x000000),
    (12, 17, 6, 1, 0xFFFFFF),
    (6, 16, 3, 1, -3),
    (5, 21, 14, 3, 0x000000),
    (6, 21, 12, 2, 0xBBBBBB),
  ];
  static const List<(int, int, int, int, int)> _small = [
    (2, 1, 12, 13, 0x000000),
    (3, 2, 10, 11, 0xCCCCCC),
    (3, 2, 9, 1, 0xFFFFFF),
    (3, 2, 1, 10, 0xFFFFFF),
    (12, 3, 1, 10, 0x999999),
    (4, 3, 8, 6, 0x000000),
    (5, 4, 6, 4, -1),
    (8, 10, 4, 1, 0x000000),
    (4, 10, 2, 1, -3),
    (3, 14, 10, 2, 0x000000),
    (4, 14, 8, 1, 0xBBBBBB),
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 32.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
