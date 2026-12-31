# Bottom navigation bar: `FrostedNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`FrostedNavigationRail`](navigation-rail.md) on a wider window.
- [`FrostedNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`FrostedTabBar`](tabs.md) for the sections of one page.

## How it is made

`FrostedNavigationBar(…)`

- `required List<FrostedNavItem> items`: The pages: three to five.
- `int selectedIndex = 0`: The index of the selected page.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed tab.
- `Widget? accessory`: What is above the bar, such as a player.
- `bool solid = false`: Whether the background is a plain colour without blur, as over a video.

Has to be true: `selectedIndex >= 0`.

## Its pieces

`FrostedNavItem(icon, label, …)`: A page of the navigation, for the bar at the bottom and for the sidebar: an `icon`, a `label`, and perhaps a `selectedIcon`.

- `Widget icon`: Its icon.
- `Widget label`: Its name.
- `Widget? selectedIcon`: The icon while it is selected; null keeps `icon`.

`FrostedNavItem.action(…)`: The main button of the app: a dark button with `label` in the bar at the bottom, as "Move", and with `actionLabel` in the sidebar, as "Move money". Also takes `required Widget actionLabel`. Without `selectedIcon`.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      FrostedNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
