import 'package:flutter/widgets.dart';

import '../paint/canvas.dart';
import '../paint/ground.dart';
import '../theme/theme.dart';

/// What a bar at the top or at the foot of a phone's screen is made of: smooth
/// metal with faint stripes, and a line where the page begins.
class MacOsXBarSurface extends StatelessWidget {
  /// A bar at the foot, or with [isTop] at the top.
  const MacOsXBarSurface({
    super.key,
    this.isTop = false,
    this.color,
    required this.child,
  });

  /// Whether it is at the top of the screen.
  final bool isTop;

  /// Its colour; null for its own.
  final Color? color;

  /// What stands on it.
  final Widget child;

  static const List<Color> _light = [
    Color(0xFFFFFFFF),
    Color(0xFFF6F6F6),
    Color(0xFFEBEBEB),
    Color(0xFFE2E2E2),
    Color(0xFFD6D6D6),
  ];
  static const List<Color> _dark = [
    Color(0xFF3E4045),
    Color(0xFF34363B),
    Color(0xFF2C2E32),
    Color(0xFF2A2C30),
    Color(0xFF232529),
  ];
  static const List<Color> _lightFoot = [Color(0xFFF3F3F3), Color(0xFFD9D9D9)];
  static const List<Color> _darkFoot = [Color(0xFF35373C), Color(0xFF232428)];

  static const List<Color> _stripes = [
    Color(0x66FFFFFF),
    Color(0x05000000),
    Color(0x0E000000),
    Color(0x05000000),
  ];
  static const List<Color> _darkStripes = [
    Color(0x00000000),
    Color(0x17000000),
    Color(0x2D000000),
    Color(0x17000000),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = MacOsXTheme.of(context).colors.isDark;
    final own = color;
    return MacOsXPaint(
      painter: (canvas) {
        final Size(:width, :height) = canvas.size;
        if (own != null) return canvas.rect(0, 0, width, height, own);
        canvas.blend(0, 0, width, height, switch ((isTop, isDark)) {
          (true, false) => _light,
          (true, true) => _dark,
          (false, false) => _lightFoot,
          (false, true) => _darkFoot,
        });
      },
      foregroundPainter: (canvas) => canvas.rect(
        0,
        isTop ? canvas.size.height - 1 : 0,
        canvas.size.width,
        1,
        canvas.either(
          isTop ? const Color(0xFF808080) : const Color(0xFF8A8A8A),
          const Color(0xFF08080A),
        ),
      ),
      child: MacOsXStripes(
        colors: isDark ? _darkStripes : _stripes,
        child: child,
      ),
    );
  }
}
