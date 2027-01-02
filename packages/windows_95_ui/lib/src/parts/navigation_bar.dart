import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';
import 'navigation_places.dart';

/// A menu as the first button of a [Win95NavigationBar], for what has no page of
/// its own there.
///
/// {@category Navigation}
@immutable
class Win95NavigationMenu {
  /// A menu with [entries].
  const Win95NavigationMenu({
    required this.icon,
    required this.label,
    required this.entries,
    this.banner,
  });

  /// The icon, 16 pixels wide and high.
  final Widget icon;

  /// The label.
  final String label;

  /// The rows of the menu, in order.
  final List<Win95MenuEntry> entries;

  /// As [Win95Menu.banner].
  final Widget? banner;
}

/// The main pages of an app as buttons in a bar at the bottom of the screen, as
/// on a phone. The button of the current one stays pressed.
///
/// ```dart
/// Win95NavigationBar(
///   destinations: const [
///     Win95Destination(icon: Win95Icon(Win95Icons.check), label: 'Today'),
///     Win95Destination(icon: Win95Icon(Win95Icons.more), label: 'Chats'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class Win95NavigationBar extends StatefulWidget {
  /// A bar with [destinations].
  const Win95NavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.menu,
    this.style,
  });

  /// A menu before the destinations; null for none.
  final Win95NavigationMenu? menu;

  /// The destinations, in order.
  final List<Win95Destination> destinations;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// The style of the destinations, over [Win95ThemeData.navigationStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final Win95Style? style;

  @override
  State<Win95NavigationBar> createState() => _Win95NavigationBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('menu', menu?.label, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95NavigationBarState extends State<Win95NavigationBar> {
  // While the menu is open, its button is the one that is pressed.
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final Win95NavigationBar(:destinations, :selectedIndex, :menu, :style) =
        widget;
    final layers = [style, Win95Theme.of(context).navigationStyle];
    return Win95BarFrame(
      labels: [?menu?.label, for (final place in destinations) place.label],
      layers: layers,
      group: (places) => RawNavigationGroup(
        mode: RawNavigationMode.bar,
        selectedIndex: selectedIndex,
        count: destinations.length,
        child: places,
      ),
      places: [
        if (menu != null) _menuButton(menu, layers),
        ...win95Places(
          destinations,
          selectedIndex: selectedIndex,
          onSelected: widget.onDestinationSelected,
          layers: layers,
          builder: (place, states) => Win95BarPlace(
            destination: place,
            states: {
              for (final state in states)
                if (state != WidgetState.selected || !_menuOpen) state,
            },
            layers: layers,
          ),
        ),
      ],
    );
  }

  Widget _menuButton(Win95NavigationMenu menu, List<Win95Style?> layers) =>
      Win95Menu(
        entries: menu.entries,
        banner: menu.banner,
        semanticLabel: menu.label,
        onOpenChanged: (open) => setState(() => _menuOpen = open),
        builder: (context, anchor) => RawButton(
          onPressed: anchor.toggle,
          semanticLabel: menu.label,
          excludeSemantics: true,
          mouseCursor: win95Cursor(layers),
          builder: (context, states, _) => Win95BarPlace(
            destination: Win95Destination(icon: menu.icon, label: menu.label),
            states: {...states, if (anchor.isOpen) WidgetState.selected},
            layers: layers,
          ),
        ),
      );
}
