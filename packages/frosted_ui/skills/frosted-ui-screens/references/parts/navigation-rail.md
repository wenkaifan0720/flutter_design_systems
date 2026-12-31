# Navigation rail: `FrostedNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`FrostedNavigationBar`](navigation-bar.md) on a phone.
- [`FrostedNavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`FrostedAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`FrostedNavigationRail(…)`

- `required List<FrostedNavItem> items`: The pages, as in the bar at the bottom.
- `int? selectedIndex`: The index of the selected page; null for none.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed page.
- `Widget? leading`: What is above the pages, such as the main button.
- `Widget? trailing`: What is at the bottom.
- `String? semanticLabel`: Its name for a screen reader.

Has to be true: `selectedIndex == null || selectedIndex >= 0`.

## Its pieces

`FrostedNavItem(icon, label, …)`: A page of the navigation, for the bar at the bottom and for the sidebar: an `icon`, a `label`, and perhaps a `selectedIcon`.

- `Widget icon`: Its icon.
- `Widget label`: Its name.
- `Widget? selectedIcon`: The icon while it is selected; null keeps `icon`.

`FrostedNavItem.action(…)`: The main button of the app: a dark button with `label` in the bar at the bottom, as "Move", and with `actionLabel` in the sidebar, as "Move money". Also takes `required Widget actionLabel`. Without `selectedIcon`.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
    FrostedNavItem(Icon(FrostedGlyphs.search), Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FrostedNavigationRail(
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
