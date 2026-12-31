# Bottom navigation bar: `CarbonNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`CarbonNavigationRail`](navigation-rail.md) on a wider window.
- [`CarbonSideNavigation`](navigation-drawer.md) for more places than fit.
- [`CarbonTabBar`](tabs.md) for the sections of one page.

## How it is made

`CarbonNavigationBar(…)`

- `required List<CarbonDestination> destinations`: The destinations.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination that is pressed.

## Its pieces

`CarbonDestination(…)`: One of the main pages in an app's navigation.

- `required Widget icon`: Its icon.
- `required String label`: Its label.
- `String? semanticLabel`: What a screen reader reads, when that is more than `label`, such as how many new messages there are.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CarbonDestination(icon: Icon(CarbonIcons.home), label: 'Home'),
    CarbonDestination(icon: Icon(CarbonIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      CarbonNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
