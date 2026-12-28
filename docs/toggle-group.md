# Toggle group

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for an answer in a form.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/cupertino.md).

## Choose a layout

One of them is on. Where several can be on, use `AntCheckableTag`s.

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

- `options`: The choices, in order.
- `groupValue`: The one chosen.
- `labelOf`: Each choice's words.
- `onChanged`: Called with the choice made; null turns the group off.
- `isEnabled`: Whether a choice can be made; all can when null.
- `solid`: Whether the chosen button is blue as a whole.
- `size`: How large the buttons are; their form's size when null, and the middle one outside one.
- `semanticLabel`: What a screen reader calls it; `labelText` when null.

API: [AntRadioGroup.buttons](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRadioGroup/buttons.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
