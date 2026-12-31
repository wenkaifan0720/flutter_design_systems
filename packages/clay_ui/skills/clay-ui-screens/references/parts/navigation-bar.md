# Bottom navigation bar: `ClayNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`ClayNavigationRail`](navigation-rail.md) on a wider window.
- [`ClaySidebar`](navigation-drawer.md) for more places than fit.
- [`ClayTabBar`](tabs.md) for the sections of one page.

## How it is made

`ClayNavigationBar(…)`

- `required List<ClayDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? action`: The button for the app's main action, at the end of the bar.

## Its pieces

`ClayDestination(…)`: A destination of an app, for a `ClayNavigationBar`, a `ClayNavigationRail`, a `ClaySidebar` or a `ClayScaffold`.

- `required Widget icon`: The icon.
- `required Widget label`: The label.
- `Widget? selectedIcon`: The icon while the destination is selected; null uses `icon`.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ClayDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    ClayDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ClayNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
