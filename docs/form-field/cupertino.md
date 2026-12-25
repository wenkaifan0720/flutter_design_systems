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

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
