# Bottom navigation bar

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for the sections of one page.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cupertino.md).

## Switch destinations

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    ApplianceDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ApplianceNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations in reading order.
- `selectedIndex`: Zero-based index of the visible page.
- `onSelected`: Receives the index of the chosen destination.

API: [ApplianceNavigationBar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Follow the focus indicator through the destinations. Most bars accept Tab or the arrows to reach Search and Enter to choose it.
- **Screen readers.** Read both destination names and inspect the selected state. The content identifies the page that opened.
- **Direction and type.** Compare destination order in RTL. At 200% text, check the labels beneath or beside the icons.
