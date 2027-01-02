# Select

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) for several answers.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cupertino.md).

## Choose a paper size

On a desktop the list opens at the field; on a phone the options are on a wheel.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});
  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            AntSelectOption(value: 'A4', label: 'A4'),
            AntSelectOption(value: 'A5', label: 'A5'),
            AntSelectOption(value: 'Letter', label: 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `value`: The selected value; null for none.
- `onChanged`: Called with the new value; null disables it.
- `labelText`: The label.
- `hintText`: Shown while nothing is selected.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `prefix`: What is before the selected option, such as an icon.
- `popupMatchesWidth`: Whether the list is as wide as the field; when false, it is as wide as its longest option.
- `size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `variant`: How the field looks; when null, as in its form.

API: [AntSelect](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
