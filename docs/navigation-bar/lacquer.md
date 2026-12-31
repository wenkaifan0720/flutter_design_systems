# Bottom navigation bar in Art Deco

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/lacquer.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/lacquer.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/lacquer.md) for the sections of one page.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Switch destinations

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    LacquerDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    LacquerDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      LacquerNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the destination the user pressed.

API: [LacquerNavigationBar](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. A bar on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place stands at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
