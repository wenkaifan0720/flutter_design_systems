# Form field: `HologramField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`HologramCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`HologramTooltip`](tooltip.md) for a hint about a button.

## How it is made

`HologramField(…)`

- `required Widget child`: The field.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of the help text; '' shows an error without a text.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of the field, which a tap on the label focuses.
- `bool? mergeSemantics`: Whether a screen reader reads the label and `child` as one, as for a single control.
- `Widget? counter`: What is at the end of the line under it, such as the number of characters.

Used with it: [`HologramTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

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
```
