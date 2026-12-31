// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<Fluent2NavItem> places(List<String> labels) => [
    for (final label in labels)
      Fluent2NavItem(const Icon(Fluent2Icons.home), label),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => Fluent2App(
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
      Fluent2NavigationBar(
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
      Fluent2NavigationRail(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the drawer',
    app: (labels, selected, onSelected) => alone(
      Fluent2NavigationDrawer(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the collapsed drawer',
    app: (labels, selected, onSelected) => alone(
      Fluent2NavigationDrawer(
        collapsed: true,
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  for (final (name, axis, size) in [
    ('bar', Axis.horizontal, const Size(420, 800)),
    ('rail', Axis.vertical, const Size(800, 800)),
    ('sidebar', Axis.vertical, const Size(1300, 800)),
  ]) {
    testNavigationKeys(
      'the $name of the scaffold',
      axis: axis,
      size: size,
      app: (labels, selected, onSelected) => Fluent2App(
        home: Fluent2AppShell.branches(
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          branches: [for (final _ in labels) (_) => const SizedBox()],
        ),
      ),
    );
  }
}
