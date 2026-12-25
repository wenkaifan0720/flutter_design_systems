# Navigation drawer in Retro Desktop

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/retro_desktop.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/retro_desktop.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/retro_desktop.md) for folders within folders.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose from a sidebar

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `items`: The destinations in reading order.
- `selectedIndex`: Zero-based index of the visible page.
- `onDestinationSelected`: Receives the index of the chosen destination.

API: [RetroDesktopNavigationDrawer](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopNavigationDrawer-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the panel and follow the focus indicator to a destination. Activate it to change the page.
- **Screen readers.** Read the destination names and inspect which is selected. Continue past the panel for the current page.
- **Direction and type.** Switch to RTL to move the panel to the reading start. At larger type, inspect each destination’s label in the open panel.
