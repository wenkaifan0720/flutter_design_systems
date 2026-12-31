# Bottom navigation bar: `PolariscopeNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`PolariscopeNavigationRail`](navigation-rail.md) on a wider window.
- [`PolariscopeNavigationRail`](navigation-drawer.md) for more places than fit.
- [`PolariscopeTabBar`](tabs.md) for the sections of one page.

## How it is made

`PolariscopeNavigationBar(…)`

- `required List<PolariscopeDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.

Used with it: [`PolariscopeDestination`](page.md), [`PolariscopeIcon`](plastic.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.home),
      label: 'Home',
    ),
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.search),
      label: 'Search',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      PolariscopeNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
