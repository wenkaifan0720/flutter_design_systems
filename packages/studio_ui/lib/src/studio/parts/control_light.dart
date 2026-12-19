import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// How much of a key's body shows once it has no power: it no longer stands
/// proud of the metal (its cap, its lift and its shadow fade into the panel),
/// so it reads as a key that can't be pressed. Its legend takes
/// [studioUnpoweredInk].
const double studioUnpowered = 0.4;

/// The legend of a key that takes no press: the disabled text colour, about
/// 2.5:1 on its faded face in either mode, well apart from a live legend.
/// By day a capped key [seated] on a plate shows its socket's shade through
/// its faded body, a face mid-grey, so there its legend takes the muted
/// legend to stay in sight.
Color studioUnpoweredInk(StudioColors c, {bool seated = false}) =>
    seated && c.brightness == Brightness.light ? c.legendMuted : c.disabled;

/// Intensity of the pilot light for the control's current state: lit while the keyboard is on it, warming up under
/// a pointer.
double studioControlLight(Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) return 0;
  if (states.contains(WidgetState.focused)) return 0.72;
  return states.contains(WidgetState.hovered) ? 0.5 : 0;
}

/// The keyboard's light on a part whose lamp is already [lit]: a brighter
/// lamp would barely show, so light spills from the gap round the part at
/// full strength. Clear when the part is unfocused,
/// disabled or its lamp is out.
Color studioLitFocus(
  StudioColors c,
  Set<WidgetState> states, {
  required bool lit,
}) =>
    lit &&
        states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled)
    ? c.focusRing
    : c.focusRing.withValues(alpha: 0);

/// [face] with a fault on it: its material warmed by the danger light, with
/// no line round it.
StudioDecoration studioFaultFace(StudioDecoration face, StudioColors c) =>
    face.copyWith(
      fill: Color.lerp(face.fill, c.danger, 0.2),
      fillLow: Color.lerp(face.fillLow, c.danger, 0.26),
    );

/// Brightens the lens without changing its latched state or its housing.
class StudioControlLamp extends StatelessWidget {
  /// A pilot lens showing the latched value and current input state.
  const StudioControlLamp({
    super.key,
    required this.on,
    required this.states,
    this.color,
    this.size = StudioMetrics.lampSize,
  });

  /// Whether the indicator is latched on.
  final bool on;

  /// The interaction states of the surrounding control.
  final Set<WidgetState> states;

  /// The lens colour, or the theme signal when omitted.
  final Color? color;

  /// The diameter of the lens in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    // The keyboard brightens the lens; a pointer does not: a lamp half lit would read as half on.
    final amount = studioControlLight(
      states.difference(const {WidgetState.hovered}),
    );
    final light = color ?? StudioTheme.of(context).colors.indicator;
    return Stack(
      children: [
        StudioLamp(on: on, color: light, size: size),
        if (amount > 0)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color.lerp(
                      light,
                      const Color(0xFFFFFFFF),
                      0.65,
                    )!.withValues(alpha: amount),
                    light.withValues(alpha: amount * 0.45),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
