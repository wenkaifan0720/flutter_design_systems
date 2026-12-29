# Navigation rail in HyperOS

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hyper.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hyper.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hyper.md) to change between them as the window changes.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Navigate along a rail

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
    HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HyperNavigationRail(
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
  const HyperApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The pages to switch between, each with an icon and a label.
- `selectedIndex`: The index of the page shown.
- `onDestinationSelected`: Called with the index of the chosen page.
- `extended`: Whether to show the labels beside the icons, as a sidebar.
- `header`: Content above the items.
- `footer`: Content at the bottom of the rail.
- `style`: The feel for the destinations: `corners: 0` makes the background of the current one square, and `backgroundColor` for the selected state is its colour.

API: [HyperNavigationRail](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. In the others each place is a stop.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail stands at the reading start, on the right in right-to-left text.
