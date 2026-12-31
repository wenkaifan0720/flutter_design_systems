# Navigation drawer: `NeumorphicNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`NeumorphicNavigationRail`](navigation-rail.md) for a few places with short names.
- [`NeumorphicNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`NeumorphicTreeView`](tree-view.md) for folders within folders.

## How it is made

`NeumorphicNavigationDrawer(…)`

- `required List<NeumorphicNavItem> items`: The destinations, in order.
- `int selectedIndex = 0`: The index of the selected destination.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? header`: A widget above the destinations, such as the app's brand.
- `Widget? footer`: A widget below the destinations, such as the account.
- `String? semanticLabel`: The name for a screen reader; null uses a text in the user's language.
- `double width = 280`: The width.

Has to be true: `selectedIndex >= 0`; `width > 0`.

## Its pieces

`NeumorphicNavItem(…)`: A destination in a navigation bar or a sidebar.

- `required Widget label`: The label.
- `required Widget icon`: The icon.
- `Widget? short`: A shorter label for the bar at the bottom.
- `Widget? count`: A number at the end of its row in the sidebar; null shows none.
- `Widget? badge`: What waits for the user, such as a number, on the accent colour.
- `String? badgeLabel`: What a screen reader reads for the `badge`, such as "3 new".
- `VoidCallback? onPressed`: Called when pressed; null disables it.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: NeumorphicNavigationDrawer(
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
