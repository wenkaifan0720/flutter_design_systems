# Navigation drawer

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view.md) for folders within folders.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/cupertino.md).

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
- `collapsed`: Whether it has the `collapsedWidth`.
- `onCollapsed`: Called with the new value for `collapsed` when the button at the bottom is pressed; null shows no button.
- `width`: The width.
- `dark`: Whether it has white text on `AntColors.sider`, also in light mode, or with false dark text on `AntColors.container`.
- `header`: What is above the menu and doesn't scroll, such as the logo.
- `footer`: What is below the menu and doesn't scroll.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Parameters of AntMenu

- `items`: The items, in order.
- `value`: The value of the selected item; null for none.
- `onChanged`: Called with the value of the pressed item; null disables the items.
- `mode`: Whether it is at the side or at the top.
- `collapsed`: Whether only the icons are shown, in a column 80 wide.
- `dark`: Whether it has white text on a dark background.
- `initiallyOpen`: The values of the submenus that are open at first; when null, those with `value` in them.

API: [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer is at the reading start, on the right in right-to-left text.
