# Form field: `AntInput`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`AntCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`AntTooltip`](tooltip.md) for a hint about a button.

## How it is made

With the constructors and parameters on the page [Text field](text-field.md): it is the same component.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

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
```
