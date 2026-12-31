// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:flutter/widgets.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<SpectrumDestination> places(List<String> labels) => [
    for (final label in labels)
      SpectrumDestination(
        icon: const SpectrumIcon(SpectrumIcons.home),
        label: label,
      ),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => SpectrumApp(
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
      SpectrumNavigationBar(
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
      SpectrumSideNavigation(
        isCollapsed: true,
        destinations: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the side navigation',
    app: (labels, selected, onSelected) => alone(
      SpectrumSideNavigation(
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
      app: (labels, selected, onSelected) => SpectrumApp(
        home: SpectrumScaffold(
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          body: const SizedBox(),
        ),
      ),
    );
  }
}
