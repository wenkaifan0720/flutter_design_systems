// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:flutter/widgets.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<NothingDestination> places(List<String> labels) => [
    for (final label in labels)
      NothingDestination(
        icon: const NothingIcon(NothingIcons.home),
        label: label,
      ),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => NothingApp(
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
      NothingNavigationBar(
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
      NothingNavigationRail(
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the sidebar',
    app: (labels, selected, onSelected) => alone(
      NothingNavigationRail(
        extended: true,
        destinations: places(labels),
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
      app: (labels, selected, onSelected) => NothingApp(
        home: NothingScaffold(
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          body: const SizedBox(),
        ),
      ),
    );
  }
}
