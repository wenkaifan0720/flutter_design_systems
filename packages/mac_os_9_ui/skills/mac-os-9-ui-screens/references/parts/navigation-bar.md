# Bottom navigation bar: `MacOs9NavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`MacOs9NavigationRail`](navigation-rail.md) on a wider window.
- [`MacOs9NavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`MacOs9Tabs`](tabs.md) for the sections of one page.

## How it is made

`MacOs9NavigationBar(…)`

- `required List<MacOs9Destination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.

Used with it: [`MacOs9Destination`](page.md), [`MacOs9Icon`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.home), label: 'Home'),
    MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      MacOs9NavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
