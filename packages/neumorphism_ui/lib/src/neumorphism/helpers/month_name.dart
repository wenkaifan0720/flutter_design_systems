// The name over the days of a calendar, whose press shows the months of the year, and the height of those.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'cap_label.dart';
import 'day_face.dart';
import 'panel.dart';

/// The name over the days of a calendar. With [onPressed] it is a button.
class NeumorphicMonthName extends StatelessWidget {
  /// The name [label].
  const NeumorphicMonthName(this.label, {super.key, required this.onPressed});

  /// The name, such as "November 2026".
  final String label;

  /// Shows the months of the year, or the years.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final name = Semantics(
      header: true,
      liveRegion: true,
      child: Text(label, style: t.textTheme.title, textAlign: TextAlign.center),
    );
    if (onPressed == null) return name;
    final shape = t.shapes.corner(t.shapes.cap);
    return RawButton(
      onPressed: onPressed,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => CustomPaint(
        foregroundPainter: states.contains(WidgetState.focused)
            ? neumorphicFocusLift(t, shape)
            : null,
        child: Stack(
          children: [
            Positioned.fill(
              child: NeumorphicDaySurface(
                shape: shape,
                hovered: states.contains(WidgetState.hovered),
                pressed: states.contains(WidgetState.pressed),
                child: const SizedBox.shrink(),
              ),
            ),
            ConstrainedBox(
              // As high as the arrows beside it.
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: neumorphicLabel(name),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The least height of a month, a quarter or a year in the calendar below it.
class NeumorphicPeriodHeight extends InheritedWidget {
  /// Gives [height] to the calendar in [child].
  const NeumorphicPeriodHeight({
    super.key,
    required this.height,
    required super.child,
  });

  /// The least height.
  final double height;

  /// The least height at [context]; 0 where none is given.
  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicPeriodHeight>()
          ?.height ??
      0;

  @override
  bool updateShouldNotify(NeumorphicPeriodHeight old) => height != old.height;
}
