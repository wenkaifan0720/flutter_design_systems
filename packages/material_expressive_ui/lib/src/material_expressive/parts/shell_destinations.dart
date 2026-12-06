import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The destinations ui_core's shell built (its navigation builder's), for
/// an Expressive bar or rail to lay out in place of presses of its own:
/// `ExpressiveNavigationBar` and `ExpressiveNavigationRail` under
/// `ExpressiveAppShell`. Each paints its destinations through the bar's
/// [ExpressiveDestinationStyle].
class ExpressiveShellDestinations extends InheritedWidget {
  /// Publishes the shell's [destinations] and its [group] to the bar or
  /// rail in [child].
  const ExpressiveShellDestinations({
    required this.destinations,
    required this.group,
    required super.child,
    super.key,
  });

  /// The shell's destinations, built: each presses, takes the keys and
  /// speaks round the destination its bar paints.
  final List<Widget> destinations;

  /// Marks a bar's destinations, laid out, as the tab bar
  /// (`RawNavigationDetails.group`).
  final Widget Function(Widget destinations) group;

  /// The shell's destinations over [context]; null outside the shell.
  static ExpressiveShellDestinations? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveShellDestinations>();

  @override
  bool updateShouldNotify(ExpressiveShellDestinations oldWidget) =>
      !identical(destinations, oldWidget.destinations);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<Widget Function(Widget destinations)>.has(
        'group',
        group,
      ),
    );
  }
}

/// Paints the shell's destination [index] in [states].
typedef ExpressiveDestinationPainter = Widget Function(
  BuildContext context,
  int index,
  Set<WidgetState> states,
);

/// What a bar or a rail paints the shell's destinations with, set round
/// them.
class ExpressiveDestinationStyle extends InheritedWidget {
  /// The bar's [paint] for the destinations in [child].
  const ExpressiveDestinationStyle({
    required this.paint,
    required super.child,
    super.key,
  });

  /// The bar's painter.
  final ExpressiveDestinationPainter paint;

  @override
  bool updateShouldNotify(ExpressiveDestinationStyle oldWidget) =>
      paint != oldWidget.paint;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<ExpressiveDestinationPainter>.has('paint', paint),
    );
  }
}

/// A destination in ui_core's shell: whatever the bar or the rail
/// it stands in paints for it.
class ExpressiveShellDestination extends StatelessWidget {
  /// Destination [index] in [states].
  const ExpressiveShellDestination({
    required this.index,
    required this.states,
    super.key,
  });

  /// The destination's place.
  final int index;

  /// Its states, as the shell's press reports them.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveDestinationStyle>()!
      .paint(context, index, states);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', index))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}
