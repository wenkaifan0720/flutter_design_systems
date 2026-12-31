// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:civic_ui/civic_parts.dart' show CivicRailScope;
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<CivicNavigationDestination> places(List<String> labels) => [
    for (final label in labels)
      CivicNavigationDestination(
        icon: const Icon(LucideIcons.house),
        label: label,
      ),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => CivicApp(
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
      CivicNavigationBar(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the rail',
    app: (labels, selected, onSelected) => alone(
      CivicRailScope(
        child: CivicNavigationBar(
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
        ),
      ),
    ),
  );
  testNavigationKeys(
    'the side navigation',
    app: (labels, selected, onSelected) => alone(
      CivicSideNavigation(
        destinations: places(labels),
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
      app: (labels, selected, onSelected) => CivicApp(
        home: CivicAppShell.branches(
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
