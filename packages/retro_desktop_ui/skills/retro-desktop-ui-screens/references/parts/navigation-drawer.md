# Navigation drawer: `RetroDesktopNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`RetroDesktopNavigationRail`](navigation-rail.md) for a few places with short names.
- [`RetroDesktopNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`RetroDesktopTreeView`](tree-view.md) for folders within folders.

## How it is made

`RetroDesktopNavigationDrawer(…)`

- `required List<RetroDesktopNavItem> items`: The pages.
- `int selectedIndex = 0`: The open page.
- `ValueChanged<int>? onDestinationSelected`: Called with the page that is pressed.
- `Widget? header`: What is above the pages.
- `Widget? footer`: What is below the pages.
- `String? semanticLabel`: The name for a screen reader; null takes one in the app's language.

Has to be true: `selectedIndex >= 0`.

Used with it: [`RetroDesktopNavItem`](page.md), [`RetroDesktopSurface`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: RetroDesktopSurface(
      child: Column(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RetroDesktopNavigationDrawer(
                items: destinations,
                selectedIndex: selected,
                onDestinationSelected: (next) =>
                    setState(() => selected = next),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(selected == 0 ? 'Home page' : 'Search page'),
        ],
      ),
    ),
  );
}
```
