# Bottom navigation bar: `LedgerNavBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`LedgerSideBar`](navigation-rail.md) on a wider window.
- [`LedgerSideBar`](navigation-drawer.md) for more places than fit.
- [`LedgerTabs`](tabs.md) for the sections of one page.

## How it is made

`LedgerNavBar(…)`

- `required List<LedgerNavItem> items`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination that is pressed.
- `bool raised = true`: Whether the middle one of five destinations is a round button.
- `LedgerShellAction? action`: The main action, as a round button in the middle.
- `Widget? accessory`: A widget that floats above the bar.

## Its pieces

`LedgerNavItem(icon, label, …)`: A destination of a `LedgerNavBar`, a `LedgerSideBar` or a `LedgerAppShell`.

- `Widget icon`: Its icon, usually an `Icon`.
- `String label`: Its label.
- `Widget? selectedIcon`: The icon while it is selected; null keeps `icon`.

`LedgerNavItem.action(…)`: The main action among the destinations, shown as a round button in the tab bar and as a button called `actionLabel` in the sidebar. Also takes `required String actionLabel`. Without `selectedIcon`.

Used with it: [`LedgerShellAction`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    LedgerNavItem(Icon(LucideIcons.house), 'Home'),
    LedgerNavItem(Icon(LucideIcons.search), 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      LedgerNavBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
