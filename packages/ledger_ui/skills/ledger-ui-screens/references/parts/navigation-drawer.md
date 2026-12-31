# Navigation drawer: `LedgerSideBar`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`LedgerNavBar`](navigation-bar.md) on a phone, for three to five places.

## How it is made

`LedgerSideBar(…)`

- `required List<LedgerNavItem> items`: The destinations.
- `required int? selectedIndex`: The index of the selected destination; null for none.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination that is pressed.
- `bool raised = true`: Whether the middle one of five destinations is the main action, as a green button.
- `LedgerShellAction? action`: The main action, when it isn't one of the `items`.
- `Widget? brand`: The app's name beside its logo; null shows neither.
- `bool profileSelected = false`: Whether the profile is open, so that it is selected at the bottom.
- `bool extended = true`: Whether it is the sidebar; false for a rail with icons only.

## Its pieces

`LedgerNavItem(icon, label, …)`

- `Widget icon`: Its icon, usually an `Icon`.
- `String label`: Its label.
- `Widget? selectedIcon`: The icon while it is selected; null keeps `icon`.

`LedgerNavItem.action(…)`: The main action among the destinations, shown as a round button in the tab bar and as a button called `actionLabel` in the sidebar. Also takes `required String actionLabel`. Without `selectedIcon`.

Used with it: [`LedgerShellAction`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: LedgerSideBar(
              items: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}
```
