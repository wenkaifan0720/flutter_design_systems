# Navigation rail in Material (Flutter)

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/material.md) to change between them as the window changes.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Navigate along a rail

```dart
import 'package:material_ui/material_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const railDestinations = [
    NavigationRailDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: Text('Home'),
    ),
    NavigationRailDestination(icon: Icon(Icons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NavigationRail(
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
          labelType: NavigationRailLabelType.all,
          destinations: railDestinations,
        ),
        const VerticalDivider(width: 1),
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
  const MaterialApp(
    home: Scaffold(body: Center(child: SwitchDestination())),
  ),
);
```

## Parameters

- `destinations`: The destinations, as NavigationRailDestination icons with labels.
- `selectedIndex`: The index of the current place.
- `onDestinationSelected`: Called with the index of the chosen place.
- `labelType`: Shows every label, only the current one, or none.
- `extended`: Whether the rail widens to show labels beside the icons.
- `leading`: A widget above the places, such as a FloatingActionButton.

API: [NavigationRail](https://pub.dev/documentation/material_ui/latest/material_ui/NavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
