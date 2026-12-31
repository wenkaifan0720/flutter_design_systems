# Navigation rail in Hologram

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hologram.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hologram.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hologram.md) to change between them as the window changes.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Navigate along a rail

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  static const destinations = [
    HologramDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    HologramDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];
  int selected = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: Row(
      children: [
        HologramNavigationRail(
          extended: false,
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
  const HologramApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The sections.
- `selectedIndex`: The index of the current section.
- `onDestinationSelected`: Called with the index of the chosen section.
- `style`: Its style, over `HologramThemeData.navigationStyle`, as in `HologramNavigationBar.style`.
- `extended`: Whether it is a sidebar.
- `action`: A button above the sections, for the main action.

API: [HologramNavigationRail](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. A rail on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail stands at the reading start, on the right in right-to-left text.
