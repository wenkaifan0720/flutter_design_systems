# Bottom navigation bar: `BrutalNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`BrutalNavigationRail`](navigation-rail.md) on a wider window.
- [`BrutalSideNavigation`](navigation-drawer.md) for more places than fit.
- [`BrutalTabBar`](tabs.md) for the sections of one page.

## How it is made

`BrutalNavigationBar(…)`

- `required List<BrutalDestination> destinations`: The main pages, two to five.
- `required int selectedIndex`: The index of the selected page.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of a page when it is chosen.

## Its pieces

`BrutalDestination(…)`: A main page of the app, for the navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while the page is selected; null uses `icon`.
- `required Widget label`: The name.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      BrutalNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
