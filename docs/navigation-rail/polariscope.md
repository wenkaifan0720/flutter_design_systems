# Navigation rail in Polariscope

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/polariscope.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/polariscope.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/polariscope.md) to change between them as the window changes.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Navigate along a rail

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.home),
      label: 'Home',
    ),
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.search),
      label: 'Search',
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PolariscopeNavigationRail(
          destinations: destinations,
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
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The places, each a glyph and a label.
- `selectedIndex`: The place shown.
- `onDestinationSelected`: Receives the chosen place's index.
- `extended`: Whether labels stand beside the glyphs: the sidebar.
- `header`: Above the places.
- `action`: A key above the places, such as a floating action button.
- `footer`: At the foot of the rail.

API: [PolariscopeNavigationRail](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
