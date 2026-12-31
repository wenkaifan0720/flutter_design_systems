# Bottom navigation bar: `TermNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`TermNavigationRail`](navigation-rail.md) on a wider window.
- [`TermSideBar`](navigation-drawer.md) for more places than fit.
- [`TermTabBar`](tabs.md) for the sections of one page.

## How it is made

`TermNavigationBar(…)`

- `required List<TermNavigationDestination> destinations`: The pages.
- `required int selectedIndex`: The open page.
- `required ValueChanged<int>? onDestinationSelected`: Called with the page that is pressed.

Used with it: [`TermNavigationDestination`](screen.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    TermNavigationDestination(label: Text('Home'), glyph: Text('#')),
    TermNavigationDestination(label: Text('Search'), glyph: Text('?')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      TermNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
