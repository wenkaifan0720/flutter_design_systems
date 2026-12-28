# Navigation rail

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell.md) to change between them as the window changes.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cupertino.md).

## Navigate along a rail

Drawn in, the list shows its icons only. Rest the pointer on one, or tab to it, to read its name.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  String selected = 'Home';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AntSider(
          collapsed: true,
          child: AntMenu<String>(
            dark: true,
            collapsed: true,
            value: selected,
            onChanged: (next) => setState(() => selected = next),
            items: const [
              AntMenuItem(
                value: 'Home',
                label: 'Home',
                icon: AntIcon(AntIcons.homeOutlined),
              ),
              AntMenuItem(
                value: 'Search',
                label: 'Search',
                icon: AntIcon(AntIcons.searchOutlined),
              ),
            ],
          ),
        ),
        Expanded(child: Center(child: Text('$selected page'))),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `collapsed`: Whether it is drawn in.
- `collapsedWidth`: How wide it is drawn in.
- `onCollapsed`: Called with whether it is to be drawn in: a bar at its foot when given.
- `dark`: Whether it is dark, in a light app too.
- `header`: What stands over the menu and does not scroll: the app's sign.
- `footer`: What stands under the menu and does not scroll.
- `child`: The menu.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Parameters of AntMenu

- `items`: The places, in order.
- `value`: The one that shows; null for none.
- `onChanged`: Called with the place chosen; null turns the menu off.
- `collapsed`: Whether only its icons show, in a column 80 wide. A name opens its places beside it then.

API: [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the destinations and move down the rail. Activate Search if moving focus alone leaves Home selected.
- **Screen readers.** Inspect the destination names and selected state, then read the content next to the rail.
- **Direction and type.** The rail sits at the reading start. Switch to RTL to move it to the other side of the content and try larger text at phone width.
