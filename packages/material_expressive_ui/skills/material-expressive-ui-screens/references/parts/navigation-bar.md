# Bottom navigation bar: `ExpressiveNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`ExpressiveNavigationRail`](navigation-rail.md) on a wider window.
- [`ExpressiveNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`ExpressiveTabBar`](tabs.md) for the sections of one page.

## How it is made

`ExpressiveNavigationBar(…)`

- `required List<ExpressiveNavItem> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `ExpressiveNavItemPosition itemPosition = ExpressiveNavItemPosition.top`: Whether the icons are above or before the labels.
- `ExpressiveNavigationBarArrangement arrangement = ExpressiveNavigationBarArrangement.equalWeight`: How the destinations share the width.

Has to be true: `selectedIndex >= 0`.

## Its pieces

`ExpressiveNavItemPosition`: `top`, `start`

`ExpressiveNavigationBarArrangement`: `equalWeight`, `centered`

Used with it: [`ExpressiveNavItem`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ExpressiveNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
