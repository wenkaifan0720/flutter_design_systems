// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<RetroDesktopNavItem> places(List<String> labels) => [
    for (final label in labels)
      RetroDesktopNavItem(
        label: label,
        short: label,
        icon: const Icon(RetroDesktopGlyphs.folder),
      ),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => RetroDesktopApp(
    home: Align(
      alignment: Alignment.topLeft,
      child: bar
          ? SizedBox(width: 420, child: navigation)
          : SizedBox(height: 600, child: navigation),
    ),
  );

  testNavigationKeys(
    'the bar',
    axis: Axis.horizontal,
    app: (labels, selected, onSelected) => alone(
      RetroDesktopNavigationBar(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the bar with a button',
    axis: Axis.horizontal,
    app: (labels, selected, onSelected) => alone(
      RetroDesktopNavigationBar(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
        action: RetroDesktopAppAction(
          icon: const Icon(RetroDesktopGlyphs.search),
          label: 'New',
          onPressed: () {},
        ),
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the rail',
    app: (labels, selected, onSelected) => alone(
      RetroDesktopNavigationRail(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the drawer',
    app: (labels, selected, onSelected) => alone(
      RetroDesktopNavigationDrawer(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  for (final (name, axis, size) in [
    ('bar', Axis.horizontal, const Size(420, 800)),
    ('top bar', Axis.horizontal, const Size(1300, 800)),
  ]) {
    testNavigationKeys(
      'the $name of the scaffold',
      axis: axis,
      size: size,
      app: (labels, selected, onSelected) => RetroDesktopApp(
        home: RetroDesktopAppShell.branches(
          brand: 'Planner',
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          branches: [for (final _ in labels) (_) => const SizedBox()],
        ),
      ),
    );
  }
}
