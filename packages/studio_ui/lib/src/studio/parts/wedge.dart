import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../theme.dart';

/// The sign of a row that opens: toward its words while shut, down while open, in
/// both reading directions.
class StudioWedge extends StatelessWidget {
  /// A wedge, which points down when [isOpen].
  const StudioWedge({
    super.key,
    required this.isOpen,
    this.size = StudioIconSizes.small,
  });

  /// Whether the row is open.
  final bool isOpen;

  /// How large it is.
  final double size;

  @override
  Widget build(BuildContext context) => Transform.flip(
    // Turned, then mirrored.
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: AnimatedRotation(
      turns: isOpen ? 0 : -0.25,
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 140),
      child: StudioGlyph(
        RawGlyph.expand,
        size: size,
        color: StudioTheme.of(context).colors.legendMuted,
      ),
    ),
  );
}
