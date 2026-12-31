# Bottom navigation bar: `StreamlineNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`StreamlineNavigationRail`](navigation-rail.md) on a wider window.
- [`StreamlineNavigationRail`](navigation-drawer.md) for more places than fit.
- [`StreamlineTabBar`](tabs.md) for the sections of one page.

## How it is made

`StreamlineNavigationBar(…)`

- `required List<StreamlineDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination the user pressed; null disables them.

Used with it: [`StreamlineDestination`](page.md), [`StreamlineIcon`](instruments.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.home),
      label: 'Home',
    ),
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.search),
      label: 'Search',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      StreamlineNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
