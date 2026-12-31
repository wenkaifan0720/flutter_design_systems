# Bottom navigation bar: `NothingNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`NothingNavigationRail`](navigation-rail.md) on a wider window.
- [`NothingNavigationRail`](navigation-drawer.md) for more places than fit.
- [`NothingTabBar`](tabs.md) for the sections of one page.

## How it is made

`NothingNavigationBar(…)`

- `required List<NothingDestination> destinations`: The destinations, three to five of them.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination that is pressed; null disables it.

Used with it: [`NothingDestination`](page.md), [`NothingIcon`](icons-and-pictures.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Home'),
    NothingDestination(icon: NothingIcon(NothingIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      NothingNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
