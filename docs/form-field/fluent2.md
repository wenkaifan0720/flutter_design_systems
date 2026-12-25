# Form field in Fluent 2

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/fluent2.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/fluent2.md) for a hint about a button.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Name a project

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `labelText`: Visible name for the entry.
- `helperText`: Instruction displayed beside the entry.
- `validationMessage`: Validation message for a one-letter project name.

API: [Fluent2FormField](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2FormField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
