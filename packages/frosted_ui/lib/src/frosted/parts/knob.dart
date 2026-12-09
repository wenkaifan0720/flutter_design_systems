import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'own_pointer.dart';
import 'panel.dart';

/// How far a knob swells under a pointer, and while the keyboard holds it.
const double frostedKnobPointed = 1.09, frostedKnobHeld = 1.18;

/// A slider's knob as [states] have it. A knob is paint, which no clearing
/// shows on and whose white rim no light shows on, so its size says the state:
/// under a pointer or a press it swells a little, and while the keyboard holds
/// it it swells further and rises on its shadow, its rim lit
/// ([frostedRingFor]).
Widget frostedKnobFor(
  BuildContext context,
  Set<WidgetState> states,
  Widget face, {
  required double radius,
  OutlinedBorder? shape,
}) {
  final motion = FrostedMotion.of(context);
  return FrostedOwnPointer(
    child: AnimatedScale(
      scale: states.contains(WidgetState.focused)
          ? frostedKnobHeld
          : frostedPointed(states)
          ? frostedKnobPointed
          : 1,
      duration: motion.fast,
      curve: motion.curve,
      child: frostedRingFor(states, face, radius: radius, shape: shape),
    ),
  );
}
