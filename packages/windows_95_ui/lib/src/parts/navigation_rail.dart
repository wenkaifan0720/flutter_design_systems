import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'navigation_places.dart';

/// The pages of an app as a dark column of icons at the side of a window.
///
/// ```dart
/// Win95NavigationRail(
///   destinations: places,
///   selectedIndex: index,
///   onDestinationSelected: (value) => setState(() => index = value),
/// )
/// ```
///
/// {@category Navigation}
class Win95NavigationRail extends StatelessWidget {
  /// Creates a column with a button for each of [destinations].
  const Win95NavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.width = 80,
    this.style,
  });

  /// The pages.
  final List<Win95Destination> destinations;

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

  /// How it differs from the theme's [Win95ThemeData.navigationRailStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, Win95Theme.of(context).navigationRailStyle];
    return Win95RailFrame(
      width: win95RailWidth(context, width, destinations),
      layers: layers,
      leading: leading,
      trailing: trailing,
      group: (places) => RawNavigationGroup(
        mode: RawNavigationMode.rail,
        selectedIndex: selectedIndex,
        count: destinations.length,
        child: places,
      ),
      places: win95Places(
        destinations,
        selectedIndex: selectedIndex,
        onSelected: onDestinationSelected,
        layers: layers,
        builder: (place, states) => Builder(
          builder: (context) =>
              Win95RailPlace(place: place, states: states, layers: layers),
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
      ..add(DoubleProperty('width', width, defaultValue: 80))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
