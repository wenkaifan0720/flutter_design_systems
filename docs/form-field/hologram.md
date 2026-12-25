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

- `child`: The control.
- `labelText`: The label over it.
- `helperText`: Help under it.
- `errorText`: The error under it, in place of the help.
- `required`: Whether a value is required: a star after the label.
- `mergeSemantics`: Whether the label and the control are one node to a screen reader.

API: [HologramField](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
