// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<ClayDestination> places(List<String> labels) => [
    for (final label in labels)
      ClayDestination(icon: const Icon(LucideIcons.house), label: Text(label)),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => ClayApp(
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
      ClayNavigationBar(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
        action: ClayButton(onPressed: () {}, child: const Text('New')),
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the rail',
    app: (labels, selected, onSelected) => alone(
      ClayNavigationRail(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the sidebar',
    app: (labels, selected, onSelected) => alone(
      ClaySidebar(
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
      app: (labels, selected, onSelected) => ClayApp(
        home: ClayScaffold.branches(
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          branches: [for (final _ in labels) (_) => const SizedBox()],
        ),
      ),
    );
  }
}
