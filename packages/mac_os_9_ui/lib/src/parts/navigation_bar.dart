import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'navigation_places.dart';

/// The main pages of an app as tabs that hang from the bottom of the page, as on a
/// phone. The tab of the current one is a part of the page.
///
/// ```dart
/// MacOs9NavigationBar(
///   destinations: const [
///     MacOs9Destination(icon: Calendar(), label: 'Today'),
///     MacOs9Destination(icon: People(), label: 'Chats'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9NavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const MacOs9NavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The destinations, in order.
  final List<MacOs9Destination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// The style of the destinations, over [MacOs9ThemeData.navigationStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, MacOs9Theme.of(context).navigationStyle];
    return MacOs9BarFrame(
      destinations: destinations,
      layers: layers,
      group: (places) => RawNavigationGroup(
        mode: RawNavigationMode.bar,
        selectedIndex: selectedIndex,
        count: destinations.length,
        child: places,
      ),
      places: macOs9Places(
        destinations,
        selectedIndex: selectedIndex,
        onSelected: onDestinationSelected,
        layers: layers,
        builder: (place, states) =>
            MacOs9BarPlace(destination: place, states: states, layers: layers),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
