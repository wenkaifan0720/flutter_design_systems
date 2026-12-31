# Navigation drawer: `CivicSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`CivicNavigationBar`](navigation-rail.md) for a few places with short names.
- [`CivicNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`CivicTree`](tree-view.md) for folders within folders.

## How it is made

`CivicSideNavigation(…)`

- `required List<CivicNavigationDestination> destinations`: The items, in order.
- `required int selectedIndex`: The index of the current item.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed item; null disables them.
- `Widget? header`: Shown above the items.
- `Widget? footer`: Shown below the items.

## Its pieces

`CivicNavigationDestination(…)`: An item of a `CivicNavigationBar`, a `CivicSideNavigation` or a `CivicAppShell`.

- `required Widget icon`: The icon.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? selectedIcon`: The icon while it is the current page; `icon` when null.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    CivicNavigationDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CivicSideNavigation(
              destinations: destinations,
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
