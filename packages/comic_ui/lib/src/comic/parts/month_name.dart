import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../knobs.dart' show ComicSpace;
import 'style_guard.dart';
import '../press.dart';
import '../theme.dart';
import 'corners.dart';
import 'lettering.dart' show comicCalendarScaleMost;

/// The name over the days of a calendar. A press shows the months of the year.
class ComicMonthName extends StatelessWidget {
  /// The name [label]; without [onPressed] it is a text.
  const ComicMonthName(
    this.label, {
    super.key,
    required this.look,
    required this.onPressed,
  });

  /// The name, such as "November 2026".
  final String label;

  /// The style of the calendar.
  final RawStyleOf look;

  /// Shows the months.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    // The month's name grows at most twice, as Material's calendar header:
    // larger, it broke mid-word.
    final name = Semantics(
      header: true,
      liveRegion: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: comicCalendarScaleMost,
        // Clear of the arrows beside it and their print.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ComicSpace.tight),
          child: Text(
            label,
            style: comicTextStyle(t.type.title, look),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
    if (onPressed == null) return name;
    return RawButton(
      onPressed: onPressed,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) => ComicHighlight(
        states: states,
        shape: comicShapeOr(look, t.shapes.small, t, RawCorner.small),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: comicTargetOf(context)),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ComicSpace.close),
              child: name,
            ),
          ),
        ),
      ),
    );
  }
}

/// The height of a month, a quarter or a year in the calendar below it.
class ComicPeriodHeight extends InheritedWidget {
  /// Gives [height] to the calendar in [child].
  const ComicPeriodHeight({
    super.key,
    required this.height,
    required super.child,
  });

  /// The least height.
  final double height;

  /// The least height at [context]; 0 where none is given.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicPeriodHeight>()?.height ??
      0;

  @override
  bool updateShouldNotify(ComicPeriodHeight old) => height != old.height;
}
