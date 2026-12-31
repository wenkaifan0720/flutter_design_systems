# Navigation rail: `NeumorphicNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`NeumorphicNavigationBar`](navigation-bar.md) on a phone.
- [`NeumorphicNavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`NeumorphicAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`NeumorphicNavigationRail(…)`

- `required List<NeumorphicNavItem> items`: The destinations, in order.
- `int selectedIndex = 0`: The index of the selected destination.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? leading`: A widget at the top, such as a menu button or a logo.
- `Widget? trailing`: A widget at the bottom, such as the account.
- `String? semanticLabel`: The name for a screen reader; null uses a text in the user's language.
- `double width = 88`: The width.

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

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeumorphicNavigationRail(
          items: destinations,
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
