# Form field

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip.md) for a hint about a button.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/cupertino.md).

## Name a project

With an error the outline turns red and the message shows under the field. On a phone the fields of an `AntForm` are the rows of a list.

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

- `labelText`: Its name, over it.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `required`: Whether it has to be filled in.
- `onChanged`: Called with the text at each change.

API: [AntInput](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntInput-class.html)

## Parameters of AntForm

- `children`: The fields, and what stands between them.
- `size`: How large they are.
- `variant`: How their boxes look.
- `labelPosition`: Where their names stand.
- `labelWidth`: How wide the names are where they stand beside their fields.

API: [AntForm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntForm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
