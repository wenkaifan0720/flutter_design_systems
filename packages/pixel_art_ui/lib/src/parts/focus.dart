import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/motion.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';

/// Pixel's focus: four corner brackets round [child], a pixel out from it,
/// in the theme's focus colour with a one-pixel shadow. They breathe a pixel
/// out and in twice as focus arrives, in steps, then rest (still under
/// Reduce Motion). Never a ring: the brackets are the cursor of a game menu.
///
/// ```dart
/// PixelFocusMark(shown: states.contains(WidgetState.focused), child: key)
/// ```
///
/// {@category Focus}
class PixelFocusMark extends StatefulWidget {
  /// Brackets round [child] while [shown].
  const PixelFocusMark({
    super.key,
    required this.shown,
    required this.child,
    this.gap = 1,
    this.insets = EdgeInsets.zero,
  });

  /// Whether the brackets show.
  final bool shown;

  /// Art pixels between the child's box and the brackets.
  final int gap;

  /// Art pixels of the child's box the brackets leave out (a key's band
  /// under it, a shadow), as whole art pixels.
  final EdgeInsets insets;

  /// The focused part.
  final Widget child;

  @override
  State<PixelFocusMark> createState() => _PixelFocusMarkState();
}

class _PixelFocusMarkState extends State<PixelFocusMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    if (widget.shown) _breathe();
  }

  @override
  void didUpdateWidget(PixelFocusMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shown && !oldWidget.shown) _breathe();
  }

  void _breathe() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (PixelMotion.reducedIn(context)) return;
      _breath.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  // Out and in twice at four steps a second, then still.
  int get _frame {
    final t = _breath.value;
    if (t <= 0 || t >= 1) return 0;
    return (t * 4).floor().isOdd ? 0 : 1;
  }

  @override
  Widget build(BuildContext context) {
    final colors = PixelTheme.of(context).colors;
    final i = widget.insets;
    return PixelPaint(
      repaint: _breath,
      foregroundPainter: widget.shown
          ? (canvas) => canvas.brackets(
              i.left.round(),
              i.top.round(),
              canvas.width - i.left.round() - i.right.round(),
              canvas.height - i.top.round() - i.bottom.round(),
              color: colors.focus,
              shadow: colors.shadow,
              gap: widget.gap,
              frame: _frame,
            )
          : null,
      child: widget.child,
    );
  }
}
