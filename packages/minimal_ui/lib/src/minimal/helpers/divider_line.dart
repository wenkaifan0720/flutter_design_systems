/// The line between two panes, which can be dragged.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../theme.dart';
import 'kit_paint.dart';
import 'styled.dart';

/// The line of a divider for its [states], over
/// [MinimalComponentThemes.resizable].
class MinimalDividerLine extends StatelessWidget {
  /// A line across [axis].
  const MinimalDividerLine({
    super.key,
    required this.states,
    required this.axis,
    this.hasGrip = false,
    this.style,
  });

  /// The states of the divider.
  final Set<WidgetState> states;

  /// The direction in which it is dragged.
  final Axis axis;

  /// Whether it has a grip in its middle.
  final bool hasGrip;

  /// The divider's own style.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final across = axis == Axis.horizontal;
    final ds = RawStyleOf([style, t.components.resizable], states);
    final ring = states.ring;
    final held = states.contains(WidgetState.pressed);
    final own = ds.side;
    final line =
        own?.color ??
        ds.sideColor ??
        (ring
            ? t.ring
            : held
            ? t.borderStrong
            : t.border);
    final weight = own?.width ?? (ring ? t.focusWidth : t.hairline);
    final upright = ds.boxSize(const Size(12, 24));
    final grip = across ? upright : upright.flipped;
    final gripShape = ds.outlineOr(t, RawCorner.extraSmall, t.shapes.mark);
    // A share of the run lands the divider between pixels; it is drawn
    // on the nearest one, as crisp and as light as the frame's hairline.
    return _Snap(
      ratio: MediaQuery.devicePixelRatioOf(context),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            left: across ? -(weight - t.hairline) / 2 : 0,
            right: across ? -(weight - t.hairline) / 2 : 0,
            top: across ? 0 : -(weight - t.hairline) / 2,
            bottom: across ? 0 : -(weight - t.hairline) / 2,
            child: ColoredBox(color: line),
          ),
          if (hasGrip)
            OverflowBox(
              maxWidth: grip.width,
              maxHeight: grip.height,
              child: Container(
                width: grip.width,
                height: grip.height,
                decoration: minimalFrame(
                  gripShape,
                  fill: ds.backgroundColor ?? t.card,
                  side: minimalLineSide(line, t.borderWidth),
                  shadows: ds.lift(t, null),
                ),
                // The grip names the divider as a control: the theme's
                // drag handle, turned across a divider that runs across.
                child: RotatedBox(
                  quarterTurns: across ? 0 : 1,
                  child: MinimalGlyph(
                    RawGlyph.dragHandle,
                    size: ds.iconSize ?? 10,
                    color: ds.iconColor ?? t.mutedForeground,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Moves [child] to a whole pixel, so that a thin line is sharp.
class _Snap extends SingleChildRenderObjectWidget {
  const _Snap({required this.ratio, super.child});

  /// How many pixels of the screen one of Flutter's has.
  final double ratio;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSnap(ratio);

  @override
  void updateRenderObject(BuildContext context, _RenderSnap renderObject) {
    renderObject.ratio = ratio;
  }
}

class _RenderSnap extends RenderProxyBox {
  _RenderSnap(this._ratio);

  double _ratio;
  set ratio(double value) {
    if (value == _ratio) return;
    _ratio = value;
    markNeedsPaint();
  }

  double _snap(double v) =>
      _ratio <= 0 ? v : (v * _ratio).roundToDouble() / _ratio;

  @override
  void paint(PaintingContext context, Offset offset) =>
      super.paint(context, Offset(_snap(offset.dx), _snap(offset.dy)));
}
