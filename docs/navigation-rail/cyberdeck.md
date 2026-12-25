# Navigation rail in Cyberdeck

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cyberdeck.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cyberdeck.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/cyberdeck.md) to change between them as the window changes.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Navigate along a rail

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CyberdeckDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    CyberdeckDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  // Cyberdeck's places stand in its scaffold, which picks the rail for the
  // window's width; here it is held to the rail.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: CyberdeckScaffold(
      modeForWidth: (_) => RawNavigationMode.rail,
      destinations: destinations,
      selectedIndex: selected,
      onDestinationSelected: (next) => setState(() => selected = next),
      body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations.
- `selectedIndex`: The current place.
- `onDestinationSelected`: Called with the place chosen.
- `header`: The side column's header (from 1024): the app's name.
- `action`: The main action, over the rail's destinations and under the side column's header.
- `sideFooter`: The side column's foot.
- `showNavigation`: Whether the navigation bar shows on a phone.
- `modeForWidth`: How the destinations show at the shell's width.

API: [CyberdeckScaffold](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
