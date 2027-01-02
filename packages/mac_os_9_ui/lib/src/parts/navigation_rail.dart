import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'navigation_places.dart';
import 'window_scope.dart';

/// The pages of an app as a column of buttons at the side of a window.
///
/// ```dart
/// MacOs9NavigationRail(
///   destinations: places,
///   selectedIndex: index,
///   onDestinationSelected: (value) => setState(() => index = value),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9NavigationRail extends StatelessWidget {
  /// Creates a column with a button for each of [destinations].
  const MacOs9NavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.width = 84,
    this.style,
  });

  /// The pages.
  final List<MacOs9Destination> destinations;

  /// The index of the page that shows.
  final int selectedIndex;

  /// Called with the index of a page that the user presses.
  final ValueChanged<int>? onDestinationSelected;

  /// Something above the buttons.
  final Widget? leading;

  /// Something at the bottom of the column.
  final Widget? trailing;

  /// Its width. It gets wider for a long word in large letters.
  final double width;

  /// How it differs from the theme's [MacOs9ThemeData.navigationRailStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, MacOs9Theme.of(context).navigationRailStyle];
    return MacOs9RailFrame(
      width: macOs9RailWidth(context, width, destinations),
      leading: leading,
      trailing: trailing,
      group: (places) => RawNavigationGroup(
        mode: RawNavigationMode.rail,
        selectedIndex: selectedIndex,
        count: destinations.length,
        child: places,
      ),
      places: macOs9Places(
        destinations,
        selectedIndex: selectedIndex,
        onSelected: onDestinationSelected,
        layers: layers,
        builder: (place, states) => Builder(
          builder: (context) => MacOs9RailPlace(
            place: place,
            states: macOs9Shown(context, states),
            layers: layers,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(DoubleProperty('width', width, defaultValue: 84))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
