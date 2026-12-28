# Navigation drawer

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view.md) for folders within folders.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cupertino.md).

## Choose from a sidebar

Give it to the `sider` of an `AntLayout`, which shows it in a wide window.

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
          child: AntMenu<String>(
            dark: true,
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

- `child`: The menu.
- `collapsed`: Whether it is drawn in.
- `onCollapsed`: Called with whether it is to be drawn in: a bar at its foot when given.
- `width`: How wide it is.
- `dark`: Whether it is dark, in a light app too.
- `header`: What stands over the menu and does not scroll: the app's sign.
- `footer`: What stands under the menu and does not scroll.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Parameters of AntMenu

- `items`: The places, in order.
- `value`: The one that shows; null for none.
- `onChanged`: Called with the place chosen; null turns the menu off.
- `mode`: How it lies.
- `collapsed`: Whether only its icons show, in a column 80 wide. A name opens its places beside it then.
- `dark`: Whether it stands on deep blue.
- `initiallyOpen`: The names whose places show at first; those over `value` when null.

API: [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the panel and follow the focus indicator to a destination. Activate it to change the page.
- **Screen readers.** Read the destination names and inspect which is selected. Continue past the panel for the current page.
- **Direction and type.** Switch to RTL to move the panel to the reading start. At larger type, inspect each destination’s label in the open panel.
