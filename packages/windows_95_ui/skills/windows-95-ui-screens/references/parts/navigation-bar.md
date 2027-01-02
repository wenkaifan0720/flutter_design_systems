# Bottom navigation bar: `Win95NavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`Win95NavigationRail`](navigation-rail.md) on a wider window.
- [`Win95NavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`Win95Tabs`](tabs.md) for the sections of one page.

## How it is made

`Win95NavigationBar(…)`

- `required List<Win95Destination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.
- `Win95NavigationMenu? menu`: A menu before the destinations; null for none.

## Its pieces

`Win95NavigationMenu(…)`: A menu as the first button of a `Win95NavigationBar`, for what has no page of its own there.

- `required Widget icon`: The icon, 16 pixels wide and high.
- `required String label`: The label.
- `required List<Win95MenuEntry> entries`: The rows of the menu, in order.
- As in `Win95Menu`: `banner`.

Used with it: [`Win95Destination`](page.md), [`Win95Icon`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    Win95Destination(icon: Win95Icon(Win95Icons.home), label: 'Home'),
    Win95Destination(icon: Win95Icon(Win95Icons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      Win95NavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
