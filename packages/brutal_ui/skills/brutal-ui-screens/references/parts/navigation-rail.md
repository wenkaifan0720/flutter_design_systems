# Navigation rail: `BrutalNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`BrutalNavigationBar`](navigation-bar.md) on a phone.
- [`BrutalSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`BrutalAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`BrutalNavigationRail(…)`

- `required List<BrutalDestination> destinations`: The main pages.
- `required int selectedIndex`: The index of the selected page.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of a page when it is chosen.
- `Widget? leading`: What stands above the cells, such as the logo of the app.

## Its pieces

`BrutalDestination(…)`: A main page of the app, for the navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while the page is selected; null uses `icon`.
- `required Widget label`: The name.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrutalNavigationRail(
          destinations: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
      ],
    ),
  );
}
```
