# Form field: `StudioFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`StudioCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`StudioTooltip`](tooltip.md) for a hint about a button.

## How it is made

`StudioFormField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `bool isRequired = false`: Whether it has to be filled in, which a screen reader says.
- `bool enabled = true`: Whether it can be used.
- `bool? mergeSemantics`: Whether `child` is one control named by the label (true), or a group of controls that keep their own names (false).

Used with it: [`StudioTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      child: StudioFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: StudioTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
