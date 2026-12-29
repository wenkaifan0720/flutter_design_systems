# Bottom navigation bar in Northern Lights

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/northern_lights.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/northern_lights.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/northern_lights.md) for the sections of one page.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Switch destinations

The chosen item lights up from its lower edge, and the light moves along when you choose another.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Home'),
    AuroraDestination(icon: AuroraIcon(AuroraIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      AuroraNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The pages to switch between, each with an icon and a label.
- `selectedIndex`: The index of the page shown.
- `onDestinationSelected`: Called with the index of the chosen page.

API: [AuroraNavigationBar](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. In the others each place is a stop.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place stands at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
