# Navigation rail in Mac OS 9

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/mac_os_9.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/mac_os_9.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/mac_os_9.md) to change between them as the window changes.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Navigate along a rail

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9NavigationRail(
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
  const MacOs9App(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The pages.
- `selectedIndex`: The index of the page that shows.
- `onDestinationSelected`: Called with the index of a page that the user presses.
- `leading`: Something above the buttons.
- `trailing`: Something at the bottom of the column.
- `width`: Its width.

API: [MacOs9NavigationRail](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9NavigationRail-class.html)

## Parameters of MacOs9Destination

- `icon`: The icon, 16 pixels wide and high.
- `label`: The label.
- `badge`: A short text such as the number of new messages.

API: [MacOs9Destination](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Destination-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. A rail on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail is at the reading start, on the right in right-to-left text.
