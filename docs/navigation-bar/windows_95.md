# Bottom navigation bar in Windows 95

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/windows_95.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/windows_95.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/windows_95.md) for the sections of one page.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Switch destinations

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      Win95NavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the current destination.
- `onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.
- `menu`: A menu before the destinations; null for none.

API: [Win95NavigationBar](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95NavigationBar-class.html)

## Parameters of Win95Destination

- `icon`: The icon, 16 pixels wide and high.
- `label`: The label.
- `badge`: A short text such as the number of new messages.
- `semanticLabel`: What a screen reader says; null for the `label` and the `badge`.

API: [Win95Destination](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Destination-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. A bar on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place is at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
