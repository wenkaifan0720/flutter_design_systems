# Bottom navigation bar

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for the sections of one page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cupertino.md).

## Switch destinations

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      AntTabBar(
        selectedIndex: selected,
        onChanged: (next) => setState(() => selected = next),
        items: const [
          AntTabBarItem(label: 'Home', icon: AntIcon(AntIcons.homeOutlined)),
          AntTabBarItem(
            label: 'Search',
            icon: AntIcon(AntIcons.searchOutlined),
          ),
        ],
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `items`: The tabs, in order.
- `selectedIndex`: The index of the selected tab.
- `onChanged`: Called with the index of the pressed tab; null disables all of them.
- `line`: Whether there is a line above it.
- `semanticLabel`: The name for a screen reader.

API: [AntTabBar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the bar is one Tab stop: the arrow keys go along it, and Enter or Space opens a place. A bar on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The first place is at the reading start. Keep labels to a word: at 200% text they share the width of a phone.
