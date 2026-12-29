# Form field in Cupertino (Flutter)

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cupertino.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/cupertino.md) for a hint about a button.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Name a project

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class NameProject extends StatelessWidget {
  const NameProject({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: CupertinoFormSection.insetGrouped(
        header: const Text('Project'),
        footer: const Text('For example, Field notes.'),
        children: [
          CupertinoTextFormFieldRow(
            prefix: const Text('Name'),
            placeholder: 'Project name',
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) =>
                value?.trim().length == 1 ? 'Use at least two letters.' : null,
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: NameProject())),
  ),
);
```

## Parameters

- `validator`: Returns the error for the current text, or null when it is valid; it shows under the row.
- `autovalidateMode`: When the row checks itself: on each edit after the first, or only when its Form asks.
- `prefix`: The row's label, before the input.
- `placeholder`: The text shown while the row is empty.
- `onSaved`: Called with the text when the enclosing Form saves.

API: [CupertinoTextFormFieldRow](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoTextFormFieldRow-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
