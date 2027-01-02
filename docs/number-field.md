# Number field

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker.md) for a value people look for on a scale, such as a weight.
- [Money field](https://wenkaifan0720.github.io/flutter_design_systems/docs/money-field.md) for an amount in a currency.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cupertino.md).

## Choose a quantity

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  int copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntInputNumber(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `value`: The number; null for an empty field.
- `onChanged`: Called with the new number, and with null when the field is emptied; null disables it.
- `min`: The lowest number.
- `max`: The highest number.
- `step`: How much a button or an arrow key changes it.
- `pageStep`: How much Page Up and Page Down change it; ten times `step` when null.
- `fractionDigits`: How many decimals it shows; as many as `step` has when null.
- `controls`: The buttons on a desktop.
- `prefix`: Something before the number, such as a currency.
- `suffix`: Something after the number, such as a unit.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `semanticLabel`: The name for a screen reader; `labelText` when null.

API: [AntInputNumber](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntInputNumber-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.
