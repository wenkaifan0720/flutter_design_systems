# Navigation drawer

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view.md) for folders within folders.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cupertino.md).

## Choose from a sidebar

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ApplianceSideNavigation(
              destinations: destinations,
              selectedIndex: selected,
              onSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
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

API: [ApplianceSideNavigation](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSideNavigation-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the panel and follow the focus indicator to a destination. Activate it to change the page.
- **Screen readers.** Read the destination names and inspect which is selected. Continue past the panel for the current page.
- **Direction and type.** Switch to RTL to move the panel to the reading start. At larger type, inspect each destination’s label in the open panel.
