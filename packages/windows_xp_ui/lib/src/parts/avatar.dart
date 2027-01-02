import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'panel_looks.dart';

/// A picture of a person, or the first letters of their name on a colour.
///
/// The same letters always have the same colour. An agent has a small computer:
/// [WinXpAvatar.agent].
///
/// ```dart
/// const WinXpAvatar(initials: 'MR')
/// ```
///
/// {@category Lists}
class WinXpAvatar extends StatelessWidget {
  /// A person, with [image] or else with [initials].
  const WinXpAvatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 32,
    this.semanticLabel,
    this.style,
  }) : _isAgent = false;

  /// An agent, as a small computer. Its screen has a face, or the first of
  /// [initials] when there are several agents to tell apart.
  const WinXpAvatar.agent({
    super.key,
    this.initials = '',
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

  /// Its style, over [WinXpThemeData.avatarStyle].
  ///
  /// Uses only `backgroundColor`, which is the screen of an agent,
  /// `foregroundColor` and `textStyle`.
  final WinXpStyle? style;

  static const List<Color> _colors = [
    Color(0xFF894DB3),
    Color(0xFF20776F),
    Color(0xFFAA5033),
    Color(0xFF816B15),
    Color(0xFF3E792C),
    Color(0xFF3E66C4),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([style, theme.avatarStyle], const {});
    final plain = theme.textTheme.caption;
    // The user's text size, without the larger letters for a finger.
    final grown =
        (plain.fontSize ?? 11) /
        ((WinXpTheme.isTouched(context) ? 13 : 11) * theme.pixelSize);
    final side = math.max(
      8,
      grid.round(size * (grown > 1.4 ? grown.roundToDouble() : 1)),
    );
    final ink = look.foregroundColor ?? c.onSelection;
    final ground = look.backgroundColor;
    final picture = image;
    final Widget face;
    if (_isAgent) {
      final computer = winXpComputerLook(
        side,
        screen: ground ?? const Color(0xFF2F62C4),
        hasFace: initials.isEmpty,
      );
      face = WinXpPaint(
        size: (side, side),
        painter: (canvas) => canvas.surface(computer, directional: false),
        child: initials.isEmpty
            ? null
            : winXpShift(
                context,
                0,
                -(side * 7 / 64).round(),
                _letters(context, look, ink, grid.size(side * 15 ~/ 32), 1),
              ),
      );
    } else {
      final color =
          ground ??
          _colors[initials.codeUnits.fold(0, (a, b) => (a * 26 + b) % 139) %
              _colors.length];
      face = WinXpPaint(
        size: (side, side),
        painter: (canvas) => canvas.surface(winXpAvatarLook(color)),
        foregroundPainter: (canvas) => canvas.surface(winXpAvatarEdge()),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _letters(context, look, ink, grid.size(side - 4), 2),
            if (picture != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(grid.size(3)),
                child: Image(
                  image: picture,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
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

  // As many of the initials as there is room for, at most [most].
  Widget _letters(
    BuildContext context,
    WinXpStyleOf look,
    Color color,
    double room,
    int most,
  ) {
    final grid = WinXpGrid.of(context);
    final base = look
        .text(WinXpTheme.of(context).textTheme.caption)
        .copyWith(fontWeight: FontWeight.w700);
    final times = math.max(1, (room * .4 / (base.fontSize ?? 11)).round());
    final style = base.copyWith(
      fontSize: (base.fontSize ?? 11) * times,
      shadows: [
        Shadow(
          color: const Color(0x80000000),
          offset: Offset(0, grid.unit * times),
        ),
      ],
    );
    var words = initials.characters.take(most).toString();
    if (grid.size(winXpWidthOf(context, words, style)) > room) {
      words = words.characters.first;
    }
    return WinXpAlign(
      child: winXpLabel(
        context,
        Text(words),
        style: style,
        color: color,
        alignment: Alignment.center,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 32.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
