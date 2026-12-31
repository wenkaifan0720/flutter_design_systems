// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/navigation_keys.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  List<WeDestination> places(List<String> labels) => [
    for (final label in labels)
      WeDestination(icon: const WeIcon(WeIcons.home), label: label),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => WeApp(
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
      WeNavigationBar(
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
      WeNavigationRail(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the sidebar',
    app: (labels, selected, onSelected) => alone(
      WeNavigationRail(
        extended: true,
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
      app: (labels, selected, onSelected) => WeApp(
        home: WeScaffold(
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          body: const SizedBox(),
        ),
      ),
    );
  }
}
