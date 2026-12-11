import 'package:flutter/widgets.dart';

import '../finish.dart';
import '../material.dart';
import '../theme.dart';

/// Intensity of the pilot light for the control's current state: lit under
/// the keyboard's focus. A pointer passing over lights nothing: an appliance
/// doesn't answer a hand that hasn't touched it.
double applianceControlLight(Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) return 0;
  return states.contains(WidgetState.focused) ? 0.78 : 0;
}

/// The focus backlight of a part whose lamp is already [lit]: a brighter
/// lamp would barely show, so the part's light leaks from under it instead.
/// Clear when the part is unfocused, disabled or its lamp is out.
Color applianceLitFocus(
  ApplianceColors c,
  Set<WidgetState> states, {
  required bool lit,
}) =>
    lit &&
        states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled)
    ? c.focus
    : c.focus.withValues(alpha: 0);

/// Brightens the lens without changing its latched state or its housing.
class ApplianceControlLamp extends StatelessWidget {
  /// A pilot lens showing the latched value and current input state.
  const ApplianceControlLamp({
    super.key,
    required this.lit,
    required this.states,
    this.color,
    this.size,
  });

  /// Whether the indicator is latched on.
  final bool lit;

  /// The interaction states of the surrounding control.
  final Set<WidgetState> states;

  /// The lens colour, or the theme signal when omitted.
  final Color? color;

  /// A round lens's diameter, a long one's height; the theme's
  /// [ApplianceLampStyle.size] when null.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final amount = applianceControlLight(states);
    final theme = ApplianceTheme.of(context);
    final light = color ?? theme.colors.signal;
    final form = theme.lamp.form;
    return Stack(
      children: [
        ApplianceLamp(lit: lit, color: light, size: size),
        if (amount > 0)
          Positioned.fill(
            child: DecoratedBox(
              decoration:
                  form == ApplianceLampForm.dot ||
                      form == ApplianceLampForm.ring
                  ? BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _brighten(light, amount),
                    )
                  : ShapeDecoration(
                      shape: applianceLampShape(form, size ?? theme.lamp.size),
                      gradient: _brighten(light, amount),
                    ),
            ),
          ),
      ],
    );
  }
}

Gradient _brighten(Color light, double amount) => RadialGradient(
  colors: [
    Color.lerp(light, const Color(0xFFFFFFFF), 0.65)!.withValues(alpha: amount),
    light.withValues(alpha: amount * 0.45),
  ],
);
