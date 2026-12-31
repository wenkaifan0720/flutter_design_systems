# Bottom navigation bar: `ComicNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`ComicNavigationRail`](navigation-rail.md) on a wider window.
- [`ComicNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`ComicTabBar`](tabs.md) for the sections of one page.

## How it is made

`ComicNavigationBar(…)`

- `required List<ComicNavItem> destinations`: The destinations, in order.
- `int selectedIndex = 0`: The index of the selected destination.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination, in place of its own `onPressed`.
- `ComicAppAction? action`: The app's main action, in the middle of the bar.

## Its pieces

`ComicAppAction(…)`: The main action of an app, such as to add something.

- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `required Widget icon`: The icon.
- `required String label`: The label, under the icon on a phone and beside it on a desktop.
- `required VoidCallback onPressed`: Called when pressed.
- `bool accent = true`: Whether it is filled with the accent colour.

Used with it: [`ComicNavItem`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:comic_ui/comic_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
    ComicNavItem(
      label: 'Search',
      short: 'Search',
      icon: Icon(ComicGlyphs.search),
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ComicNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
