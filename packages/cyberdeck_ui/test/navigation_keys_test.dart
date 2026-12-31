// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<CyberdeckDestination> places(List<String> labels) => [
    for (final label in labels)
      CyberdeckDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];

  for (final (name, axis, size) in [
    ('bar', Axis.horizontal, const Size(420, 800)),
    ('rail', Axis.vertical, const Size(800, 800)),
    ('sidebar', Axis.vertical, const Size(1300, 800)),
  ]) {
    testNavigationKeys(
      'the $name of the scaffold',
      axis: axis,
      size: size,
      app: (labels, selected, onSelected) => CyberdeckApp(
        home: CyberdeckScaffold.branches(
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          branches: [for (final _ in labels) (_) => const SizedBox()],
        ),
      ),
    );
  }
}
