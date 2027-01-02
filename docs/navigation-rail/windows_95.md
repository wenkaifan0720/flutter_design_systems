# Navigation rail in Windows 95

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/windows_95.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/windows_95.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/windows_95.md) to change between them as the window changes.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Navigate along a rail

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    Win95Destination(icon: Win95Icon(Win95Icons.home), label: 'Home'),
    Win95Destination(icon: Win95Icon(Win95Icons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Win95NavigationRail(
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
  const Win95App(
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

API: [Win95NavigationRail](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95NavigationRail-class.html)

## Parameters of Win95Destination

- `icon`: The icon, 16 pixels wide and high.
- `label`: The label.
- `badge`: A short text such as the number of new messages.
- `semanticLabel`: What a screen reader says; null for the `label` and the `badge`.

API: [Win95Destination](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Destination-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. A rail on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail is at the reading start, on the right in right-to-left text.
