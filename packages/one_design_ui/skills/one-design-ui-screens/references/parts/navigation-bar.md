# Bottom navigation bar: `OneNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`OneNavigationRail`](navigation-rail.md) on a wider window.
- [`OneNavigationRail`](navigation-drawer.md) for more places than fit.
- [`OneTabBar`](tabs.md) for the sections of one page.

## How it is made

`OneNavigationBar(…)`

- `required List<OneDestination> destinations`: The destinations in their order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination that is pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`OneDestination`](page.md), [`OneIcon`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    OneDestination(icon: OneIcon(OneIcons.home), label: 'Home'),
    OneDestination(icon: OneIcon(OneIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      OneNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
