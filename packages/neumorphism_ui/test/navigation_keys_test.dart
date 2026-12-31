// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:flutter/widgets.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<NeumorphicNavItem> places(List<String> labels) => [
    for (final label in labels)
      NeumorphicNavItem(
        label: Text(label),
        icon: const Icon(NeumorphicGlyphs.house),
      ),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => NeumorphicApp(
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
      NeumorphicNavigationBar(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the rail',
    app: (labels, selected, onSelected) => alone(
      NeumorphicNavigationRail(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the drawer',
    app: (labels, selected, onSelected) => alone(
      NeumorphicNavigationDrawer(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  for (final (name, axis, size) in [
    ('bar', Axis.horizontal, const Size(420, 800)),
    ('sidebar', Axis.vertical, const Size(1300, 800)),
  ]) {
    testNavigationKeys(
      'the $name of the scaffold',
      axis: axis,
      size: size,
      app: (labels, selected, onSelected) => NeumorphicApp(
        home: NeumorphicAppShell(
          destinations: [
            for (final label in labels)
              NeumorphicDestination(
                label: Text(label),
                icon: const Icon(NeumorphicGlyphs.house),
              ),
          ],
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          branches: [for (final _ in labels) (_) => const SizedBox()],
        ),
      ),
    );
  }
}
