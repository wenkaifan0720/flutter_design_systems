# Form field in Hologram

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hologram.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hologram.md) for a hint about a button.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Name a project

A tap on the label focuses the control. `HologramTextField` takes the same label, help and error itself.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramField(
          labelText: 'Project name',
          helperText: 'For example, Field notes.',
          errorText: tooShort ? 'Use at least two letters.' : null,
          child: HologramTextField(
            onChanged: (value) =>
                setState(() => tooShort = value.trim().length == 1),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `child`: The field.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of the help text; '' shows an error without a text.
- `required`: Whether it has to be filled in.
- `mergeSemantics`: Whether a screen reader reads the label and `child` as one, as for a single control.

API: [HologramField](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
