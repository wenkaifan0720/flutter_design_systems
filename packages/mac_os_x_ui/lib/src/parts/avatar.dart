import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'icon.dart';

/// A picture of a person, or the first letters of their name on a round gem.
///
/// The same letters always have the same colour. An agent has a small computer:
/// [MacOsXAvatar.agent].
///
/// ```dart
/// const MacOsXAvatar(initials: 'MR')
/// ```
///
/// {@category Lists}
class MacOsXAvatar extends StatelessWidget {
  /// A person, with [image] or else with [initials].
  const MacOsXAvatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 32,
    this.semanticLabel,
    this.style,
  }) : _isAgent = false;

  /// An agent, as a small computer.
  const MacOsXAvatar.agent({
    super.key,
    this.size = 32,
    this.semanticLabel,
    this.style,
  }) : initials = '',
       image = null,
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

  /// Its style, over [MacOsXThemeData.avatarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOsXStyle? style;

  // Each from the top down.
  static const List<List<Color>> _colors = [
    [Color(0xFFA86AD0), Color(0xFF6A2F96)],
    [Color(0xFF4F7FC4), Color(0xFF214C8E)],
    [Color(0xFF978025), Color(0xFF6A5406)],
    [Color(0xFF339085), Color(0xFF0D6158)],
    [Color(0xFFC06C4D), Color(0xFF93341A)],
    [Color(0xFF55903E), Color(0xFF27641A)],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final look = RawStyleOf([style, theme.avatarStyle], const {});
    final side =
        size * (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1, 1.6);
    final Widget face;
    if (_isAgent) {
      face = MacOsXIcon(MacOsXIcons.agent, size: side);
    } else {
      final own = look.backgroundColor;
      final colors = own == null
          ? _colors[initials.codeUnits.fold(0, (a, b) => (a * 2 + b) % 97) %
                _colors.length]
          : [Color.lerp(own, const Color(0xFFFFFFFF), .2)!, own];
      final picture = image;
      final letters = Text(
        initials,
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.caption
            .copyWith(
              fontSize: side * .36,
              fontWeight: FontWeight.w700,
              color: look.foregroundColor ?? const Color(0xFFFFFFFF),
              shadows: const [
                Shadow(
                  color: Color(0x80000000),
                  offset: Offset(0, 1),
                  blurRadius: 1,
                ),
              ],
            )
            .merge(look.textStyle),
      );
      face = MacOsXPaint(
        painter: (canvas) {
          final box = Offset.zero & canvas.size;
          canvas
            ..blend(
              0,
              0,
              box.width,
              box.height,
              colors,
              corners: BorderRadius.circular(box.width / 2),
            )
            ..blend(
              box.width * .16,
              box.height * .05,
              box.width * .68,
              box.height * .3,
              const [Color(0x9EFFFFFF), Color(0x1AFFFFFF)],
              corners: BorderRadius.all(
                Radius.elliptical(box.width * .34, box.height * .15),
              ),
            );
        },
        foregroundPainter: (canvas) => canvas.canvas.drawOval(
          (Offset.zero & canvas.size).deflate(.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = canvas.either(
              const Color(0x59000000),
              const Color(0x8C000000),
            ),
        ),
        child: SizedBox.square(
          dimension: side,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: FittedBox(fit: BoxFit.scaleDown, child: letters),
              ),
              if (picture != null)
                ClipOval(
                  child: Image(
                    image: picture,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
            ],
          ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 32.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
