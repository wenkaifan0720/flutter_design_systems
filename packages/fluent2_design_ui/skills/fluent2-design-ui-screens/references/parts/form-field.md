# Form field: `Fluent2FormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`Fluent2CheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`Fluent2Tooltip`](tooltip.md) for a hint about a button.

## How it is made

`Fluent2FormField(…)`

- `required Widget child`: The control, such as a `Fluent2TextField`.
- `String? labelText`: The label above it.
- `Widget? label`: Shown instead of `labelText`, which still names the control for a screen reader.
- `bool required = false`: Whether a red asterisk after the label shows that the field is required.
- `String? helperText`: The help text under it.
- `Widget? helper`: Shown instead of `helperText`.
- `String? validationMessage`: The message under the control, usually what is wrong.
- `Widget? validation`: Shown instead of `validationMessage`.
- `Fluent2ValidationState? validationState`: What the message says; when null, an error if there is a `validationMessage` or a `validation`.
- `Widget? info`: The content of an info button's popover beside the label; null shows no button.
- `Fluent2FieldOrientation orientation = Fluent2FieldOrientation.vertical`: Whether the label is above the control or beside it.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size of the text.
- `bool? mergeSemantics`: Whether a screen reader gets the label and the control as one item.

## Its pieces

`Fluent2FieldOrientation`: `vertical`, `horizontal`

`Fluent2InputSize`: `small`, `medium`, `large`

`Fluent2ValidationState`: `none`, `error`, `warning`, `success`

Used with it: [`Fluent2TextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Fluent2FormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        validationMessage: tooShort ? 'Use at least two letters.' : null,
        validationState: tooShort ? Fluent2ValidationState.error : null,
        child: Fluent2TextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
