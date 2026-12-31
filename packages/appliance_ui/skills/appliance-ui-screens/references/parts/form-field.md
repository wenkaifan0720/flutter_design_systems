# Form field: `ApplianceField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`ApplianceCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`ApplianceTooltip`](tooltip.md) for a hint about a button.

## How it is made

`ApplianceField(…)`

- `required Widget child`: The control.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`; with one the field has an error.
- `bool required = false`: Whether an answer is needed: the label has a mark, and a screen reader says it.
- `bool enabled = true`: Whether the control can be used; the label is fainter when not.
- `FocusNode? focusNode`: The focus node of the control, so that a press on the label gives it the focus.
- `bool? mergeSemantics`: Whether a screen reader reads the control and its label as one (true), or the label as the name of a group (false).

Used with it: [`ApplianceTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      child: ApplianceField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: ApplianceTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
