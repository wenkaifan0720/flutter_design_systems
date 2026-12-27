# Form field in HyperOS

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hyper.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hyper.md) for a hint about a button.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Name a project

With an error the field gets a red outline and the message stands under it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      child: HyperTextField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `labelText`: The label above the field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field, which gets a red outline.
- `onChanged`: Called with the text as it changes.
- `style`: The levers for this field: `corners` is how round it is, and `accent` colours the line round it while you type.

API: [HyperTextField](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
