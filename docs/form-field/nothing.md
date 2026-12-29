# Form field in Nothing OS

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/nothing.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/nothing.md) for a hint about a button.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Name a project

With an error the edge turns red and the message shows under the field.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      child: NothingTextField(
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
  const NothingApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `labelText`: The label above the field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The edge turns red.
- `onChanged`: Called with the text as it changes.

API: [NothingTextField](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
