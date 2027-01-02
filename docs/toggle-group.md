# Toggle group

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for an answer in a form.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/cupertino.md).

## Choose a layout

Exactly one is on. Where several can be on, use `AntCheckableTag`s.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntRadioGroup<String>.buttons(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (name) => name,
        groupValue: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `groupValue`: The selected option; null for none.
- `labelOf`: The label of an option.
- `onChanged`: Called with the new value; null disables all of them.
- `isEnabled`: Whether an option can be selected; all can when null.
- `solid`: Whether the selected button has a coloured background.
- `size`: The size of the buttons; when null, that of the form, or `AntSize.middle` without one.
- `semanticLabel`: The name for a screen reader; `labelText` when null.

API: [AntRadioGroup.buttons](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRadioGroup/buttons.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
