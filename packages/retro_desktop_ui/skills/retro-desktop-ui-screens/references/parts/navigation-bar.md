# Bottom navigation bar: `RetroDesktopNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`RetroDesktopNavigationRail`](navigation-rail.md) on a wider window.
- [`RetroDesktopNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`RetroDesktopTabBar`](tabs.md) for the sections of one page.

## How it is made

`RetroDesktopNavigationBar(…)`

- `required List<RetroDesktopNavItem> items`: The pages.
- `int selectedIndex = 0`: The open page.
- `RetroDesktopAppAction? action`: The main action of the app, a button in the middle of the bar.
- `ValueChanged<int>? onDestinationSelected`: Called with the page that is pressed.

Has to be true: `selectedIndex >= 0`.

## Its pieces

`RetroDesktopAppAction(…)`: The main action of an app: a button in the middle of a phone's bar, and an icon in the menu bar of a wide window.

- `required Widget icon`: Its icon.
- `required String label`: Its name, for a tooltip and a screen reader.
- `required VoidCallback onPressed`: Called when pressed.
- `bool accent = false`: Whether the icon has the accent colour.

Used with it: [`RetroDesktopNavItem`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    RetroDesktopNavItem(
      label: 'Home',
      short: 'Home',
      icon: Icon(RetroDesktopGlyphs.folder),
    ),
    RetroDesktopNavItem(
      label: 'Search',
      short: 'Search',
      icon: Icon(RetroDesktopGlyphs.search),
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      RetroDesktopNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
