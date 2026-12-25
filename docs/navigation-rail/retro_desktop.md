# Navigation rail in Retro Desktop

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/retro_desktop.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/retro_desktop.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/retro_desktop.md) to change between them as the window changes.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Navigate along a rail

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: RetroDesktopSurface(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RetroDesktopNavigationRail(
            items: destinations,
            selectedIndex: selected,
            onDestinationSelected: (next) => setState(() => selected = next),
          ),
          Expanded(
            child: Center(
              child: Text(selected == 0 ? 'Home page' : 'Search page'),
            ),
          ),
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

API: [RetroDesktopNavigationRail](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
