# Form field

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip.md) for a hint about a button.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/cupertino.md).

## Name a project

On a phone the fields of an `AntForm` are the rows of a list.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});
  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: AntInput(
        labelText: 'Project name',
        hintText: 'Name the project',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `labelText`: The label.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `required`: Whether it must be filled in.
- `onChanged`: Called with the text when it changes.

API: [AntInput](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntInput-class.html)

## Parameters of AntForm

- `children`: The fields, and anything between them.
- `size`: The size of the fields.
- `variant`: How the fields look on a desktop.
- `labelPosition`: Where the labels are.
- `labelWidth`: The width of the labels when they are before the fields.

API: [AntForm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntForm-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error are at the reading start and wrap.
