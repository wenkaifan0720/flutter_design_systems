# Bottom navigation bar: `GlossNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`GlossNavigationRail`](navigation-rail.md) on a wider window.
- [`GlossSidebar`](navigation-drawer.md) for more places than fit.
- [`GlossTabBar`](tabs.md) for the sections of one page.

## How it is made

`GlossNavigationBar(…)`

- `required List<GlossDestination> destinations`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination pressed.
- `Widget? action`: The app's main action, as a round button at the end of the bar.

## Its pieces

`GlossDestination(…)`: One of an app's main pages, for `GlossAppShell`, `GlossNavigationBar`, `GlossNavigationRail` and `GlossSidebar`.

- `required Widget icon`: The icon; an `Icon` takes the bar's size and colour.
- `required Widget label`: Its name.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? selectedIcon`: The icon while it is selected; `icon` when null.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    GlossDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    GlossDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      GlossNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
