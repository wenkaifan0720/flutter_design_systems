# Form field in Material (Flutter)

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/material.md) for a hint about a button.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Name a project

```dart
import 'package:material_ui/material_ui.dart';

class NameProject extends StatelessWidget {
  const NameProject({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) =>
          value?.trim().length == 1 ? 'Use at least two letters.' : null,
      decoration: const InputDecoration(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        border: OutlineInputBorder(),
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: NameProject())),
  ),
);
```

## Parameters

- `validator`: Returns the error for the current text, or null when it is valid.
- `autovalidateMode`: When the field checks itself: on each edit after the first, or only when its Form asks.
- `decoration`: The label, helper and border; the error replaces the helper.
- `initialValue`: The text the field starts with.
- `onSaved`: Called with the text when the enclosing Form saves.

API: [TextFormField](https://pub.dev/documentation/material_ui/latest/material_ui/TextFormField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
