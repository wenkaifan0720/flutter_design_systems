// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:flutter/widgets.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<LedgerNavItem> places(List<String> labels) => [
    for (final label in labels)
      LedgerNavItem(const Icon(LucideIcons.house), label),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => LedgerApp(
    currency: 'USD',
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
      LedgerNavBar(
        items: places(labels),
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
      LedgerNavBar(
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
        action: LedgerShellAction(
          icon: const Icon(LucideIcons.plus),
          label: 'New',
          onPressed: (_) {},
        ),
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the rail',
    app: (labels, selected, onSelected) => alone(
      LedgerSideBar(
        extended: false,
        items: places(labels),
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
  testNavigationKeys(
    'the side bar',
    app: (labels, selected, onSelected) => alone(
      LedgerSideBar(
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
      app: (labels, selected, onSelected) => LedgerApp(
        currency: 'USD',
        home: LedgerAppShell.branches(
          brand: const Text('Plan'),
          destinations: places(labels),
          selectedIndex: selected,
          onDestinationSelected: onSelected,
          branches: [for (final _ in labels) (_) => const SizedBox()],
        ),
      ),
    );
  }
}
