# Navigation drawer: `ExpressiveNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`ExpressiveNavigationRail`](navigation-rail.md) for a few places with short names.
- [`ExpressiveNavigationBar`](navigation-bar.md) on a phone, for three to five places.

## How it is made

`ExpressiveNavigationDrawer(…)`

- `required List<ExpressiveNavItem> destinations`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? header`: Something above the destinations, such as a title.

`ExpressiveNavigationDrawer.show(context, …)` gives `Future<int?>`: Opens a drawer over the page, and returns the index of the chosen destination, or null when the user closes it.

- `BuildContext context`: A context inside the app.
- `required List<ExpressiveNavItem> destinations`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `Widget? header`: Something above the destinations, such as a title.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.

Used with it: [`ExpressiveNavItem`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
    ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ExpressiveNavigationDrawer(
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
