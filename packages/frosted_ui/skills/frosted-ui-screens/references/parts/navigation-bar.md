# Bottom navigation bar: `FrostedNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`FrostedNavigationRail`](navigation-rail.md) on a wider window.
- [`FrostedNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`FrostedTabBar`](tabs.md) for the sections of one page.

## How it is made

`FrostedNavigationBar(…)`

- `required List<FrostedNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? accessory`: What rides over the slab (a now-playing strip).
- `bool solid = false`: Paint the solid background and blur nothing (the media background).

## Its pieces

`FrostedNavItem(icon, label, …)`

- `Widget icon`: The destination's glyph.
- `Widget label`: The destination's name.
- `Widget? selectedIcon`: The glyph while it is the current destination; null keeps `icon`.

`FrostedNavItem.action(…)`: The app's main act as a tab (the text colour pill on a phone), whose text colour button in the sidebar says `actionLabel`: "Move money" where the pill is "Move". Also takes `required Widget actionLabel`. Without `selectedIcon`.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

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
