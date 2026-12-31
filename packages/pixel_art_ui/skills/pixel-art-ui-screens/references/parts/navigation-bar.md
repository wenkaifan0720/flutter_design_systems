# Bottom navigation bar: `PixelNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`PixelNavigationRail`](navigation-rail.md) on a wider window.
- [`PixelNavigationRail`](navigation-drawer.md) for more places than fit.
- [`PixelTabBar`](tabs.md) for the sections of one page.

## How it is made

`PixelNavigationBar(…)`

- `required List<PixelDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination the user pressed.

Used with it: [`PixelDestination`](page.md), [`PixelGapY`](page.md), [`PixelIcon`](drawn-in-pixels.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Home'),
    PixelDestination(icon: PixelIcon(PixelIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const PixelGapY(6),
      PixelNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
