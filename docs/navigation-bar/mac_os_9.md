# Bottom navigation bar in Mac OS 9

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/mac_os_9.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/mac_os_9.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/mac_os_9.md) for the sections of one page.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Switch destinations

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.home), label: 'Home'),
    MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      MacOs9NavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the current destination.
- `onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.

API: [MacOs9NavigationBar](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9NavigationBar-class.html)

## Parameters of MacOs9Destination

- `icon`: The icon, 16 pixels wide and high.
- `label`: The label.
- `badge`: A short text such as the number of new messages.

API: [MacOs9Destination](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Destination-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. A bar on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place is at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
