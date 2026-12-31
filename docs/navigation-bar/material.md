# Bottom navigation bar in Material (Flutter)

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/material.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md) for the sections of one page.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Switch destinations

```dart
import 'package:material_ui/material_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(selected == 0 ? 'Home page' : 'Search page'),
        const SizedBox(height: 12),
        NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
          destinations: destinations,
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

- `destinations`: The destinations, usually NavigationDestination icons with labels.
- `selectedIndex`: The index of the current place.
- `onDestinationSelected`: Called with the index of the chosen place.
- `labelBehavior`: Shows every label, only the current one, or none.
- `height`: The bar's height.

API: [NavigationBar](https://pub.dev/documentation/material_ui/latest/material_ui/NavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. A bar on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place stands at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
