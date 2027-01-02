# Navigation rail

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell.md) to change between them as the window changes.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cupertino.md).

## Navigate along a rail

When it is narrow, the list shows only icons. Rest the pointer on one, or Tab to it, to read its name.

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

- `collapsed`: Whether it has the `collapsedWidth`.
- `collapsedWidth`: The width while it is `collapsed`.
- `onCollapsed`: Called with the new value for `collapsed` when the button at the bottom is pressed; null shows no button.
- `dark`: Whether it has white text on `AntColors.sider`, also in light mode, or with false dark text on `AntColors.container`.
- `header`: What is above the menu and doesn't scroll, such as the logo.
- `footer`: What is below the menu and doesn't scroll.
- `child`: The menu.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Parameters of AntMenu

- `items`: The items, in order.
- `value`: The value of the selected item; null for none.
- `onChanged`: Called with the value of the pressed item; null disables the items.
- `collapsed`: Whether only the icons are shown, in a column 80 wide.

API: [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. A rail on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail is at the reading start, on the right in right-to-left text.
