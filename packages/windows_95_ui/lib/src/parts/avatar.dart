import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A picture of a person, or the first letters of their name on a colour.
///
/// The same letters always have the same colour. An agent has a small computer
/// with its letter on the screen: [Win95Avatar.agent].
///
/// ```dart
/// const Win95Avatar(initials: 'MR')
/// ```
///
/// {@category Lists}
class Win95Avatar extends StatelessWidget {
  /// A person, with [image] or else with [initials].
  const Win95Avatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 32,
    this.semanticLabel,
    this.style,
  }) : _isAgent = false;

  /// An agent, as a small computer with the first of [initials] on its screen.
  const Win95Avatar.agent({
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

  /// Its width and height. It grows with the text size.
  final double size;

  /// The name for a screen reader, if it isn't written beside it.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.avatarStyle].
  ///
  /// Uses only `backgroundColor`, which is the screen of an agent,
  /// `foregroundColor` and `textStyle`.
  final Win95Style? style;

  static const List<Color> _colors = [
    Color(0xFF800080),
    Color(0xFF000080),
    Color(0xFF6B6B00),
    Color(0xFF008080),
    Color(0xFF800000),
    Color(0xFF008000),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.avatarStyle], const {});
    final plain = theme.textTheme.caption;
    // The user's text size, without the larger letters for a finger.
    final grown =
        (plain.fontSize ?? 11) /
        ((Win95Theme.isTouched(context) ? 13 : 11) * theme.pixelSize);
    final side = math.max(
      8,
      grid.round(size * (grown > 1.4 ? grown.roundToDouble() : 1)),
    );
    final bold = look.text(plain).copyWith(fontWeight: FontWeight.w700);
    final ink = look.foregroundColor ?? c.onSelection;
    final Widget face;
    if (_isAgent) {
      final letter = initials.isEmpty ? '' : initials.characters.first;
      final times = math.max(1, side ~/ 28);
      face = Win95Paint(
        size: (side, side),
        painter: (canvas) => side < 28
            ? _draw(canvas, _small, 16, side ~/ 16, look.backgroundColor)
            : _draw(canvas, _large, 32, times, look.backgroundColor),
        child: side < 28
            ? null
            : Win95Align(
                child: win95Shift(
                  context,
                  0,
                  -4 * times,
                  win95Label(
                    context,
                    Text(letter),
                    style: win95Fitting(context, letter, bold, 18 * times),
                    color: ink,
                    alignment: Alignment.center,
                  ),
                ),
              ),
      );
    } else {
      final picture = image;
      final ground =
          look.backgroundColor ??
          _colors[initials.codeUnits.fold(0, (a, b) => (a * 2 + b) % 97) %
              _colors.length];
      face = Win95Paint(
        size: (side, side),
        painter: (canvas) =>
            canvas.rect(0, 0, canvas.width, canvas.height, ground),
        foregroundPainter: (canvas) => canvas.edge(Win95Edge.field, c),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Win95Align(
              child: win95Label(
                context,
                Text(initials),
                style: win95Fitting(context, initials, bold, side - 4),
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
      );
    }
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: face,
    );
  }

  // A computer: k is its outline, g the case, w its light, s its shadow, a the
  // screen and b the lamp.
  static void _draw(
    Win95Canvas canvas,
    Map<String, Win95Bitmap> parts,
    int width,
    int times,
    Color? screen,
  ) {
    final x = (canvas.width - width * times) ~/ 2;
    final y = (canvas.height - width * times) ~/ 2;
    for (final MapEntry(key: part, value: drawing) in parts.entries) {
      canvas.bitmap(drawing, x, y, switch (part) {
        'k' => const Color(0xFF000000),
        'w' => const Color(0xFFFFFFFF),
        's' => const Color(0xFF808080),
        'a' => screen ?? const Color(0xFF0000C0),
        'b' => const Color(0xFF00A000),
        _ => const Color(0xFFC0C0C0),
      }, times: math.max(1, times));
    }
  }

  static final Map<String, Win95Bitmap> _small = Win95Bitmap.layers(const [
    '................',
    '..kkkkkkkkkkkk..',
    '..kwwwwwwwwwsk..',
    '..kwaaaaaaaask..',
    '..kwaaaaaaaask..',
    '..kwaaaaaaaask..',
    '..kwaaaaaaaask..',
    '..kwaaaaaaaask..',
    '..kwsssssssssk..',
    '..kkkkkkkkkkkk..',
    '....kssssssk....',
    '..kkkkkkkkkkkk..',
    '..kwwwwwwwwwwk..',
    '..kggggggggbbk..',
    '..kkkkkkkkkkkk..',
    '................',
  ]);

  static final Map<String, Win95Bitmap> _large = Win95Bitmap.layers([
    '.' * 32,
    '..${'k' * 28}..',
    '..k${'w' * 25}gk..',
    '..kw${'g' * 24}sk..',
    '..kw${'g' * 24}sk..',
    '..kwgg${'k' * 20}ggsk..',
    for (var i = 0; i < 12; i++) '..kwggk${'a' * 18}kggsk..',
    '..kwgg${'k' * 20}ggsk..',
    '..kw${'g' * 24}sk..',
    '..kw${'g' * 24}sk..',
    '..kg${'s' * 25}k..',
    '..${'k' * 28}..',
    '..........${'s' * 12}..........',
    '..........${'s' * 12}..........',
    '....${'k' * 24}....',
    '....k${'w' * 22}k....',
    '....k${'g' * 22}k....',
    '....k${'g' * 16}bbbbggk....',
    '....k${'g' * 22}k....',
    '....${'k' * 24}....',
    '.' * 32,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 32.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
