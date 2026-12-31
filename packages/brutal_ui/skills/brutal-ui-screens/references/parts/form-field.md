# Form field: `BrutalFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`BrutalCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`BrutalTooltip`](tooltip.md) for a hint about a button.

## How it is made

`BrutalFormField(…)`

- `required Widget child`: The component.
- `String? labelText`: The label above it.
- `String? helperText`: The help text below it.
- `String? errorText`: The error text below it; null for none.
- `Widget? label`: A label of your own, instead of `labelText`.
- `Widget? helper`: A help text of your own, instead of `helperText`.
- `Widget? error`: An error of your own, instead of `errorText`.
- `bool required = false`: Whether an answer is needed, which the label says.
- `bool enabled = true`: Whether the component is enabled.
- `bool? mergeSemantics`: Whether a screen reader gets the texts and the component as one: true always, false never.

Used with it: [`BrutalTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      child: BrutalFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: BrutalTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
