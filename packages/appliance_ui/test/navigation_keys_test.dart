// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<ApplianceDestination> places(List<String> labels) => [
    for (final label in labels)
      ApplianceDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => ApplianceApp(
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
      ApplianceNavigationBar(
        destinations: places(labels),
        selectedIndex: selected,
        onSelected: onSelected,
        trailing: ApplianceButton(onPressed: () {}, child: const Text('New')),
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the rail',
    app: (labels, selected, onSelected) => alone(
      ApplianceNavigationRail(
        destinations: places(labels),
        selectedIndex: selected,
        onSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the side navigation',
    app: (labels, selected, onSelected) => alone(
      ApplianceSideNavigation(
        destinations: places(labels),
        selectedIndex: selected,
        onSelected: onSelected,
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
      app: (labels, selected, onSelected) => ApplianceApp(
        home: ApplianceScaffold.branches(
          destinations: places(labels),
          selectedIndex: selected,
          onSelected: onSelected,
          branches: [for (final _ in labels) (_) => const SizedBox()],
        ),
      ),
    );
  }
}
