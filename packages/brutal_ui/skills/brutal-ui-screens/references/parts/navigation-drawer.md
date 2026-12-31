# Navigation drawer: `BrutalSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`BrutalNavigationRail`](navigation-rail.md) for a few places with short names.
- [`BrutalNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`BrutalTree`](tree-view.md) for folders within folders.

## How it is made

`BrutalSideNavigation(…)`

- `required List<BrutalDestination> destinations`: The main pages.
- `required int selectedIndex`: The index of the selected page.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of a page when it is chosen.
- `Widget? header`: What stands at the top, such as the name of the app.
- `Widget? footer`: What stands at the bottom, such as the user's account.

## Its pieces

`BrutalDestination(…)`: A main page of the app, for the navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while the page is selected; null uses `icon`.
- `required Widget label`: The name.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    BrutalDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: BrutalSideNavigation(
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
