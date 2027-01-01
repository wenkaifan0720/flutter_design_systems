# Navigation rail in One UI

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/one_ui.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/one_ui.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/one_ui.md) to change between them as the window changes.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Navigate along a rail

```dart
import 'package:one_design_ui/one_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    OneDestination(icon: OneIcon(OneIcons.home), label: 'Home'),
    OneDestination(icon: OneIcon(OneIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OneNavigationRail(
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
  const OneApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations in their order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the destination that is pressed; null disables it.
- `extended`: Whether the labels are beside the icons, as in a sidebar.
- `header`: What is above the destinations.
- `footer`: What is at the bottom.

API: [OneNavigationRail](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. A rail on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail is at the reading start, on the right in right-to-left text.
