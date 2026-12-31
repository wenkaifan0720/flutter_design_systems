// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<ComicNavItem> places(List<String> labels) => [
    for (final label in labels)
      ComicNavItem(
        label: label,
        short: label,
        icon: const Icon(ComicGlyphs.house),
      ),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => ComicApp(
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
      ComicNavigationBar(
        destinations: places(labels),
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
      ComicNavigationBar(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
        action: ComicAppAction(
          icon: const Icon(ComicGlyphs.search),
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
      ComicNavigationRail(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the drawer',
    app: (labels, selected, onSelected) => alone(
      ComicNavigationDrawer(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  for (final (name, axis, size) in [
    ('bar', Axis.horizontal, const Size(420, 800)),
    ('rail', Axis.vertical, const Size(800, 800)),
    ('top bar', Axis.horizontal, const Size(1300, 800)),
  ]) {
    testNavigationKeys(
      'the $name of the scaffold',
      axis: axis,
      size: size,
      app: (labels, selected, onSelected) => ComicApp(
        home: ComicAppShell.branches(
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
