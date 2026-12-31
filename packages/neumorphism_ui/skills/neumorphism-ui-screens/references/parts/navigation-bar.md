# Bottom navigation bar: `NeumorphicNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`NeumorphicNavigationRail`](navigation-rail.md) on a wider window.
- [`NeumorphicNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`NeumorphicTabBar`](tabs.md) for the sections of one page.

## How it is made

`NeumorphicNavigationBar(…)`

- `required List<NeumorphicNavItem> items`: The destinations, in order.
- `int selectedIndex = 0`: The index of the selected destination.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination.
- `NeumorphicShellAction? action`: The main action of the app, as a button in the middle of the bar.
- `Widget? header`: A widget above the destinations in the same bar, such as the total of a cart with its button.

Has to be true: `selectedIndex >= 0`.

## Its pieces

`NeumorphicNavItem(…)`: A destination in a navigation bar or a sidebar.

- `required Widget label`: The label.
- `required Widget icon`: The icon.
- `Widget? short`: A shorter label for the bar at the bottom.
- `Widget? count`: A number at the end of its row in the sidebar; null shows none.
- `Widget? badge`: What waits for the user, such as a number, on the accent colour.
- `String? badgeLabel`: What a screen reader reads for the `badge`, such as "3 new".
- `VoidCallback? onPressed`: Called when pressed; null disables it.

`NeumorphicShellAction(…)`: The main action of an app, such as to add something: a round button in the bar of a phone, or a wide one in the sidebar.

- `required IconData icon`: The icon.
- `required void Function(BuildContext) onPressed`: Called when it is pressed, with a context below the app's navigator.
- `String? label`: The label.
- `bool accent = true`: Whether the button has the accent colour.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    NeumorphicNavItem(
      label: Text('Home'),
      short: Text('Home'),
      icon: Icon(NeumorphicGlyphs.house),
    ),
    NeumorphicNavItem(
      label: Text('Search'),
      short: Text('Search'),
      icon: Icon(NeumorphicGlyphs.search),
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      NeumorphicNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
