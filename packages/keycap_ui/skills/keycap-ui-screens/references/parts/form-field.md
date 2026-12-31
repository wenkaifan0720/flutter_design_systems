# Form field: `KeycapField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`KeycapCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`KeycapTooltip`](tooltip.md) for a hint about a button.

## How it is made

`KeycapField(…)`

- `required Widget child`: The control, such as a select or a group of checkboxes.
- `String? labelText`: The label above it, which is also the name for a screen reader.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `bool invalid = false`: Whether the control shows an error without a text.
- `bool required = false`: Whether an answer is required: the label gets a star, and a screen reader says so.
- `bool enabled = true`: Whether the control can be used.
- `FocusNode? focusNode`: The focus node of the control, so that a tap on the label focuses it.
- `bool? mergeSemantics`: Whether a screen reader reads the label and the control as one.

Used with it: [`KeycapTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      child: KeycapField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: KeycapTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
