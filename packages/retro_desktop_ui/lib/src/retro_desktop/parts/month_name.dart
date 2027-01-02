// The name over the days of a calendar, whose press shows the months of the year, and the height of those.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../press.dart';
import '../theme.dart';
import '../tokens.dart';
import 'common.dart' show retroDesktopHeldWell;
import 'layout.dart' show retroDesktopWholeWords;

/// The name over the days of a calendar. With [onPressed] it is a button.
class RetroDesktopMonthName extends StatelessWidget {
  /// The name [label].
  const RetroDesktopMonthName(this.label, {super.key, required this.onPressed});

  /// The name, such as "November 2026".
  final String label;

  /// Shows the months of the year, or the years.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // It never breaks inside the month at large text: "December" over "2026", not "Decembe" over "r 2026".
    final name = Semantics(
      liveRegion: true,
      child: retroDesktopWholeWords(
        label,
        t.textTheme.chrome,
        Text(
          label,
          textAlign: TextAlign.center,
          style: t.textTheme.chrome.copyWith(color: t.colors.text),
        ),
      ),
    );
    if (onPressed == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: RetroDesktopSpacing.s6),
        child: name,
      );
    }
    return RawButton(
      onPressed: onPressed,
      builder: (context, states, _) => RetroDesktopHighlight(
        shape: t.shapes.small,
        hovered: states.contains(WidgetState.hovered),
        focused: states.contains(WidgetState.focused),
        child: retroDesktopHeldWell(
          t,
          held: states.contains(WidgetState.pressed),
          child: ConstrainedBox(
            // As high as the arrows beside it.
            constraints: BoxConstraints(
              minHeight: RetroDesktopChromeMetrics.targetOf(context),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RetroDesktopSpacing.s6,
                  vertical: RetroDesktopSpacing.s4,
                ),
                child: name,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}

/// The least height of a month, a quarter or a year in the calendar below it.
class RetroDesktopPeriodHeight extends InheritedWidget {
  /// Gives [height] to the calendar in [child].
  const RetroDesktopPeriodHeight({
    super.key,
    required this.height,
    required super.child,
  });

  /// The least height.
  final double height;

  /// The least height at [context]; 0 where none is given.
  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<RetroDesktopPeriodHeight>()
          ?.height ??
      0;

  @override
  bool updateShouldNotify(RetroDesktopPeriodHeight old) => height != old.height;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('height', height));
  }
}
